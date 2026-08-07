locals {
  full_prefix = "${var.name_prefix}-${var.environment}"

  common_tags = {
    Project     = var.name_prefix
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  instance_arns = [
    for id in var.managed_instance_ids :
    "arn:aws:ec2:${var.aws_region}:${data.aws_caller_identity.current.account_id}:instance/${id}"
  ]
}

data "aws_caller_identity" "current" {}

# -----------------------------------------------------------------------------
# Packaging — zip the handler and upload to an existing AWS S3 bucket.
# Lambda deployment packages must be pulled from AWS S3; R2 is not a valid
# source even though it is API-compatible for general object storage.
# -----------------------------------------------------------------------------

data "archive_file" "handler_zip" {
  type        = "zip"
  source_file = "${path.module}/src/handler.py"
  output_path = "${path.module}/build/handler.zip"
}

resource "aws_s3_object" "handler_package" {
  bucket = var.lambda_artifact_bucket
  key    = "${var.lambda_artifact_prefix}handler-${data.archive_file.handler_zip.output_sha256}.zip"
  source = data.archive_file.handler_zip.output_path
  etag   = data.archive_file.handler_zip.output_md5

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# IAM — Lambda execution role
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "lambda_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_exec" {
  name               = "${local.full_prefix}-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_trust.json
  tags               = local.common_tags
}

data "aws_iam_policy_document" "lambda_permissions" {
  statement {
    sid       = "DescribeAnyInstance"
    actions   = ["ec2:DescribeInstances"]
    resources = ["*"]
  }

  statement {
    sid       = "StartStopManagedInstancesOnly"
    actions   = ["ec2:StartInstances", "ec2:StopInstances"]
    resources = local.instance_arns
  }

  statement {
    sid       = "WriteLogs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.lambda.arn}:*"]
  }
}

resource "aws_iam_role_policy" "lambda_permissions" {
  name   = "${local.full_prefix}-lambda-policy"
  role   = aws_iam_role.lambda_exec.id
  policy = data.aws_iam_policy_document.lambda_permissions.json
}

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${local.full_prefix}"
  retention_in_days = var.lambda_log_retention_days
  tags              = local.common_tags
}

# -----------------------------------------------------------------------------
# Compute
# -----------------------------------------------------------------------------

resource "aws_lambda_function" "power_toggle" {
  function_name = local.full_prefix
  role          = aws_iam_role.lambda_exec.arn
  handler       = "handler.lambda_handler"
  runtime       = "python3.12"
  timeout       = var.lambda_timeout_seconds

  s3_bucket = var.lambda_artifact_bucket
  s3_key    = aws_s3_object.handler_package.key

  source_code_hash = data.archive_file.handler_zip.output_base64sha256

  environment {
    variables = {
      AWS_REGION_TARGET    = var.aws_region
      MANAGED_INSTANCE_IDS = join(",", var.managed_instance_ids)
      LOG_LEVEL            = "INFO"
    }
  }

  depends_on = [aws_cloudwatch_log_group.lambda]
  tags       = local.common_tags
}

# -----------------------------------------------------------------------------
# Scheduling — EventBridge Scheduler (successor to EventBridge Rules + cron)
# Gives per-schedule IAM roles, flexible time windows, and native timezone
# support instead of always-UTC cron on a shared rule bus.
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "scheduler_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["scheduler.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "scheduler_invoke" {
  name               = "${local.full_prefix}-scheduler-role"
  assume_role_policy = data.aws_iam_policy_document.scheduler_trust.json
  tags               = local.common_tags
}

data "aws_iam_policy_document" "scheduler_invoke_lambda" {
  statement {
    actions   = ["lambda:InvokeFunction"]
    resources = [aws_lambda_function.power_toggle.arn]
  }
}

resource "aws_iam_role_policy" "scheduler_invoke_lambda" {
  name   = "${local.full_prefix}-scheduler-invoke-policy"
  role   = aws_iam_role.scheduler_invoke.id
  policy = data.aws_iam_policy_document.scheduler_invoke_lambda.json
}

resource "aws_scheduler_schedule" "stop" {
  name                = "${local.full_prefix}-stop"
  schedule_expression = var.stop_schedule_expression
  schedule_expression_timezone = var.schedule_timezone

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.power_toggle.arn
    role_arn = aws_iam_role.scheduler_invoke.arn
    input    = jsonencode({ action = "stop" })
  }
}

resource "aws_scheduler_schedule" "start" {
  name                = "${local.full_prefix}-start"
  schedule_expression = var.start_schedule_expression
  schedule_expression_timezone = var.schedule_timezone

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.power_toggle.arn
    role_arn = aws_iam_role.scheduler_invoke.arn
    input    = jsonencode({ action = "start" })
  }
}
