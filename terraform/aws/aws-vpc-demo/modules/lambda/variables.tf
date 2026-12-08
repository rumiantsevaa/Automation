variable "project_name" {
  type = string
}

variable "env" {
  type = string
}

variable "region" {
  type        = string
  description = "AWS region of the EC2 instance (used in the IAM ARN and Lambda env)"
}

variable "private_instance_id" {
  type        = string
  description = "ID of the EC2 instance to stop"
}

variable "schedule_expression" {
  type        = string
  description = "EventBridge schedule for the stop job"
  default     = "rate(10 minutes)"
}
