output "lambda_function_arn" {
  value       = aws_lambda_function.stop_private_ec2.arn
  description = "ARN of the Lambda function"
}

output "lambda_function_name" {
  value       = aws_lambda_function.stop_private_ec2.function_name
  description = "Name of the Lambda function"
}

output "eventbridge_rule_arn" {
  value       = aws_cloudwatch_event_rule.stop_ec2_event_rule.arn
  description = "ARN of the EventBridge rule"
}
