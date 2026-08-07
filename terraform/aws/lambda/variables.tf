variable "aws_region" {
  description = "AWS region hosting the EC2 instances, Lambda, and Scheduler."
  type        = string
}

variable "name_prefix" {
  description = "Prefix applied to all created resource names."
  type        = string
  default     = "ec2-scheduler"
}

variable "environment" {
  description = "Environment tag applied to all resources (e.g. dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "managed_instance_ids" {
  description = "EC2 instance IDs this scheduler is allowed to start/stop."
  type        = list(string)

  validation {
    condition     = length(var.managed_instance_ids) > 0
    error_message = "Provide at least one instance ID in managed_instance_ids."
  }
}

variable "lambda_artifact_bucket" {
  description = "Existing S3 bucket used to host the Lambda deployment package (must be AWS S3, not R2 — Lambda cannot load code from a non-AWS endpoint)."
  type        = string
}

variable "lambda_artifact_prefix" {
  description = "Key prefix within lambda_artifact_bucket for the packaged zip."
  type        = string
  default     = "ec2-scheduler/"
}

variable "stop_schedule_expression" {
  description = "EventBridge Scheduler expression for the stop action, e.g. cron(40 10 * * ? *) or rate(1 day)."
  type        = string
  default     = "cron(40 10 * * ? *)"
}

variable "start_schedule_expression" {
  description = "EventBridge Scheduler expression for the start action."
  type        = string
  default     = "cron(42 10 * * ? *)"
}

variable "schedule_timezone" {
  description = "IANA timezone the cron expressions above are evaluated in."
  type        = string
  default     = "UTC"
}

variable "lambda_timeout_seconds" {
  description = "Lambda function timeout in seconds."
  type        = number
  default     = 60
}

variable "lambda_log_retention_days" {
  description = "CloudWatch Logs retention for the Lambda's log group."
  type        = number
  default     = 14
}
