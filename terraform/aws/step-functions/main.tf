data "aws_caller_identity" "current" {}

# --- Permanent layer: roles, SSM document, SNS topic -----------------------
# All the "meaty" content (trust policies, permission policies, the check
# script itself) lives in templates/ as its own file, not inlined here.

resource "aws_sns_topic" "patch_audit" {
  name = "${var.project_name}-reports"
}

resource "aws_sns_topic_subscription" "reports" {
  for_each  = toset(var.sns_topic_subscribers)
  topic_arn = aws_sns_topic.patch_audit.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_iam_role" "step_functions_execution" {
  name               = "${var.project_name}-stepfunctions-role"
  assume_role_policy = file("${path.module}/templates/trust-policy-states.json")
}

resource "aws_iam_role_policy" "step_functions_execution" {
  name = "patch-audit-orchestration"
  role = aws_iam_role.step_functions_execution.id

  policy = templatefile("${path.module}/templates/policy-step-functions-execution.json.tftpl", {
    project_name  = var.project_name
    aws_region    = var.aws_region
    account_id    = data.aws_caller_identity.current.account_id
    sns_topic_arn = aws_sns_topic.patch_audit.arn
  })
}

resource "aws_iam_role" "lambda_aggregator" {
  name               = "${var.project_name}-lambda-aggregator-role"
  assume_role_policy = file("${path.module}/templates/trust-policy-lambda.json")
}

resource "aws_iam_role_policy_attachment" "lambda_aggregator_basic" {
  role       = aws_iam_role.lambda_aggregator.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role" "lambda_list_instances" {
  name               = "${var.project_name}-lambda-list-instances-role"
  assume_role_policy = file("${path.module}/templates/trust-policy-lambda.json")
}

resource "aws_iam_role_policy_attachment" "lambda_list_instances_basic" {
  role       = aws_iam_role.lambda_list_instances.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_list_instances" {
  name   = "describe-instances"
  role   = aws_iam_role.lambda_list_instances.id
  policy = file("${path.module}/templates/policy-lambda-list-instances.json")
}

resource "aws_ssm_document" "apt_security_check" {
  name            = "${var.project_name}-apt-security-check"
  document_type   = "Command"
  document_format = "JSON"

  content = jsonencode({
    schemaVersion = "2.2"
    description   = "Simulate-only check for pending apt security updates"
    mainSteps = [
      {
        action = "aws:runShellScript"
        name   = "checkAptSecurityUpdates"
        inputs = {
          timeoutSeconds = "90"
          # The actual script lives in templates/apt-security-check.sh —
          # read as plain lines, never hand-escaped into YAML/JSON here.
          runCommand = compact(split("\n", file("${path.module}/templates/apt-security-check.sh")))
        }
      }
    ]
  })
}

# --- Per-run layer: lambdas + state machine ---------------------------------

data "archive_file" "list_instances_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/list_instances.py"
  output_path = "${path.module}/.build/list_instances.zip"
}

data "archive_file" "aggregate_report_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/aggregate_report.py"
  output_path = "${path.module}/.build/aggregate_report.zip"
}

resource "aws_lambda_function" "list_instances" {
  function_name    = "${var.project_name}-list-instances"
  role             = aws_iam_role.lambda_list_instances.arn
  handler          = "list_instances.handler"
  runtime          = "python3.12"
  timeout          = 30
  filename         = data.archive_file.list_instances_zip.output_path
  source_code_hash = data.archive_file.list_instances_zip.output_base64sha256

  depends_on = [
    aws_iam_role_policy_attachment.lambda_list_instances_basic,
    aws_iam_role_policy.lambda_list_instances,
  ]
}

resource "aws_lambda_function" "aggregate_report" {
  function_name    = "${var.project_name}-aggregate-report"
  role             = aws_iam_role.lambda_aggregator.arn
  handler          = "aggregate_report.handler"
  runtime          = "python3.12"
  timeout          = 30
  filename         = data.archive_file.aggregate_report_zip.output_path
  source_code_hash = data.archive_file.aggregate_report_zip.output_base64sha256

  depends_on = [aws_iam_role_policy_attachment.lambda_aggregator_basic]
}

resource "aws_sfn_state_machine" "patch_audit" {
  name     = "${var.project_name}-state-machine"
  role_arn = aws_iam_role.step_functions_execution.arn

  definition = templatefile("${path.module}/templates/step-functions.json.tftpl", {
    lambda_list_instances_arn  = aws_lambda_function.list_instances.arn
    lambda_aggregator_arn      = aws_lambda_function.aggregate_report.arn
    sns_topic_arn              = aws_sns_topic.patch_audit.arn
    ssm_document_name          = aws_ssm_document.apt_security_check.name
    instance_tag_key           = var.instance_tag_key
    instance_tag_value         = var.instance_tag_value
    ssm_command_timeout_seconds = var.ssm_command_timeout_seconds
    poll_interval_seconds      = var.poll_interval_seconds
    map_max_concurrency        = var.map_max_concurrency
  })

  depends_on = [aws_iam_role_policy.step_functions_execution]
}

# Kick off one execution right after apply, mirroring a manual "run it now".
resource "null_resource" "trigger_execution" {
  triggers = {
    state_machine_arn = aws_sfn_state_machine.patch_audit.id
    definition_hash   = sha256(aws_sfn_state_machine.patch_audit.definition)
  }

  provisioner "local-exec" {
    command = "aws stepfunctions start-execution --state-machine-arn ${aws_sfn_state_machine.patch_audit.id} --input '{}'"
  }

  depends_on = [
    aws_sfn_state_machine.patch_audit,
    aws_lambda_function.list_instances,
    aws_lambda_function.aggregate_report,
  ]
}
