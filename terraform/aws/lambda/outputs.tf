output "lambda_function_arn" {
  value = aws_lambda_function.power_toggle.arn
}

output "lambda_function_name" {
  value = aws_lambda_function.power_toggle.function_name
}

output "stop_schedule_arn" {
  value = aws_scheduler_schedule.stop.arn
}

output "start_schedule_arn" {
  value = aws_scheduler_schedule.start.arn
}
