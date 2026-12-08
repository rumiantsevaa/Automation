# Auto-stop job: a scheduled Lambda that stops one EC2 instance (cost saving
# for a demo environment). The code is zipped locally and uploaded directly,
# no S3 bucket needed.

# -------------------------------------------------------------
# Package stop_ec2.py into a zip
# -------------------------------------------------------------
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/stop_ec2.py"
  output_path = "${path.module}/stop_ec2.zip"
}

# -------------------------------------------------------------
# IAM role for Lambda
# -------------------------------------------------------------
resource "aws_iam_role" "lambda_ec2_stop_role" {
  name = "${var.project_name}-${var.env}-lambda-ec2-stop-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.project_name}-${var.env}-lambda-ec2-stop-role"
  }
}

# Least privilege: describe any instance (DescribeInstances does not support
# resource-level permissions), stop only the target instance.
resource "aws_iam_role_policy" "lambda_ec2_stop_policy" {
  name = "${var.project_name}-${var.env}-lambda-ec2-stop-policy"
  role = aws_iam_role.lambda_ec2_stop_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "ec2:DescribeInstances"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "ec2:StopInstances"
        Resource = "arn:aws:ec2:${var.region}:*:instance/${var.private_instance_id}"
      }
    ]
  })
}

# CloudWatch Logs access (basic execution role)
resource "aws_iam_role_policy_attachment" "lambda_basic_logs" {
  role       = aws_iam_role.lambda_ec2_stop_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# -------------------------------------------------------------
# Lambda function
# -------------------------------------------------------------
resource "aws_lambda_function" "stop_private_ec2" {
  function_name = "${var.project_name}-${var.env}-stop-private-ec2"
  role          = aws_iam_role.lambda_ec2_stop_role.arn
  handler       = "stop_ec2.lambda_handler"
  runtime       = "python3.12"
  timeout       = 60

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      INSTANCE_ID = var.private_instance_id
      REGION      = var.region
    }
  }

  tags = {
    Name = "${var.project_name}-${var.env}-stop-private-ec2-lambda"
  }

  depends_on = [aws_iam_role_policy.lambda_ec2_stop_policy]
}

# -------------------------------------------------------------
# EventBridge: schedule -> Lambda
# -------------------------------------------------------------
resource "aws_cloudwatch_event_rule" "stop_ec2_event_rule" {
  name                = "${var.project_name}-${var.env}-stop-ec2-event-rule"
  description         = "Stop the private EC2 instance on a schedule"
  schedule_expression = var.schedule_expression

  tags = {
    Name = "${var.project_name}-${var.env}-stop-ec2-event-rule"
  }
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.stop_private_ec2.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.stop_ec2_event_rule.arn
}

resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.stop_ec2_event_rule.name
  target_id = "StopPrivateEC2Lambda"
  arn       = aws_lambda_function.stop_private_ec2.arn

  depends_on = [aws_lambda_permission.allow_eventbridge]
}
