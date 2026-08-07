variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used for the CFN stack name and resource names"
  type        = string
  default     = "ec2-patch-audit"
}

variable "sns_topic_subscribers" {
  description = "Email addresses to subscribe to the patch-audit SNS topic"
  type        = list(string)
  default     = []
}

variable "instance_tag_key" {
  description = "Optional EC2 tag key to filter which instances get audited. Leave blank to audit all running instances."
  type        = string
  default     = ""
}

variable "instance_tag_value" {
  description = "Value to match instance_tag_key against. Ignored if instance_tag_key is blank."
  type        = string
  default     = ""
}

variable "ssm_command_timeout_seconds" {
  description = "Timeout for the apt-check SSM command on each instance"
  type        = number
  default     = 120
}

variable "map_max_concurrency" {
  description = "Max number of instances Step Functions checks in parallel (0 = unbounded)"
  type        = number
  default     = 10
}

variable "poll_interval_seconds" {
  description = "How long the state machine waits between GetCommandInvocation polls"
  type        = number
  default     = 5
}
