# --- Permanent layer: roles, SSM document, SNS topic -----------------------

resource "aws_cloudformation_stack" "permanent" {
  name = "${var.project_name}-permanent"

  template_body = file("${path.module}/cfn-permanent-infra.yaml")

  parameters = {
    ProjectName = var.project_name
  }

  capabilities = ["CAPABILITY_NAMED_IAM"]
}

# Subscriptions are managed here (not in CFN) so the list can change freely
# without touching the permanent stack.
resource "aws_sns_topic_subscription" "reports" {
  for_each  = toset(var.sns_topic_subscribers)
  topic_arn = aws_cloudformation_stack.permanent.outputs["SnsTopicArn"]
  protocol  = "email"
  endpoint  = each.value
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
  role             = aws_cloudformation_stack.permanent.outputs["LambdaListInstancesRoleArn"]
  handler          = "list_instances.handler"
  runtime          = "python3.12"
  timeout          = 30
  filename         = data.archive_file.list_instances_zip.output_path
  source_code_hash = data.archive_file.list_instances_zip.output_base64sha256
}

resource "aws_lambda_function" "aggregate_report" {
  function_name    = "${var.project_name}-aggregate-report"
  role             = aws_cloudformation_stack.permanent.outputs["LambdaAggregatorRoleArn"]
  handler          = "aggregate_report.handler"
  runtime          = "python3.12"
  timeout          = 30
  filename         = data.archive_file.aggregate_report_zip.output_path
  source_code_hash = data.archive_file.aggregate_report_zip.output_base64sha256
}

resource "aws_sfn_state_machine" "patch_audit" {
  name     = "${var.project_name}-state-machine"
  role_arn = aws_cloudformation_stack.permanent.outputs["StepFunctionsRoleArn"]

  definition = templatefile("${path.module}/templates/step-functions.json.tftpl", {
    lambda_list_instances_arn  = aws_lambda_function.list_instances.arn
    lambda_aggregator_arn      = aws_lambda_function.aggregate_report.arn
    sns_topic_arn              = aws_cloudformation_stack.permanent.outputs["SnsTopicArn"]
    ssm_document_name          = aws_cloudformation_stack.permanent.outputs["SsmDocumentName"]
    instance_tag_key           = var.instance_tag_key
    instance_tag_value         = var.instance_tag_value
    ssm_command_timeout_seconds = var.ssm_command_timeout_seconds
    poll_interval_seconds      = var.poll_interval_seconds
    map_max_concurrency        = var.map_max_concurrency
  })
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
