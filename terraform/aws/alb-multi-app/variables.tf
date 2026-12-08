variable "region" {
  description = "AWS region"
  type        = string
}

variable "env" {
  description = "Environment name (e.g. development, staging, prod)"
  type        = string
}

variable "hosted_zone" {
  description = "Name of the existing public Route53 hosted zone (defined in .tfvars)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "alb_logs_bucket_name" {
  description = "S3 bucket name for ALB access logs (e.g., the Terraform backend state bucket)"
  type        = string
}

variable "ses_from_address" {
  description = "Verified SES sender address used in every instance's SES role policy"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}