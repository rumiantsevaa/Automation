output "state_machine_arn" {
  description = "ARN of the patch-audit Step Functions state machine"
  value       = aws_sfn_state_machine.patch_audit.id
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic that receives audit reports"
  value       = aws_cloudformation_stack.permanent.outputs["SnsTopicArn"]
}

output "ssm_document_name" {
  description = "Name of the SSM command document used for the apt check"
  value       = aws_cloudformation_stack.permanent.outputs["SsmDocumentName"]
}

output "permanent_stack_name" {
  description = "Name of the permanent CloudFormation stack (roles, doc, topic)"
  value       = aws_cloudformation_stack.permanent.name
}
