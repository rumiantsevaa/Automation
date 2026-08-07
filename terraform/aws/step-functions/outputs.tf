output "state_machine_arn" {
  description = "ARN of the patch-audit Step Functions state machine"
  value       = aws_sfn_state_machine.patch_audit.id
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic that receives audit reports"
  value       = aws_sns_topic.patch_audit.arn
}

output "ssm_document_name" {
  description = "Name of the SSM command document used for the apt check"
  value       = aws_ssm_document.apt_security_check.name
}

output "step_functions_role_arn" {
  description = "IAM role assumed by the Step Functions state machine"
  value       = aws_iam_role.step_functions_execution.arn
}
