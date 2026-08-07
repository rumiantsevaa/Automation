variable "region" {
  description = "AWS region"
  type        = string
}

variable "env" {
  description = "Environment name (e.g. staging, prod)"
  type        = string
}

variable "project" {
  description = "Project/app name, used as a prefix for all resources"
  type        = string
}

variable "hosted_zone" {
  description = "Existing public Route53 hosted zone name"
  type        = string
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

# ---------------------------------------------------------------------------
# Instances / ASG
# ---------------------------------------------------------------------------

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ami_id" {
  description = "AMI ID for the launch template"
  type        = string
}

variable "app_port" {
  description = "Port the application listens on (ALB target group + health check)"
  type        = number
  default     = 80
}

variable "min_size" {
  type    = number
  default = 1
}

variable "max_size" {
  type    = number
  default = 3
}

variable "desired_capacity" {
  type    = number
  default = 1
}

variable "cpu_target" {
  description = "Target average CPU utilization (%) for the ASG scaling policy"
  type        = number
  default     = 80
}

# ---------------------------------------------------------------------------
# Locals
# ---------------------------------------------------------------------------

locals {
  name_prefix = "${var.project}-${var.env}"
  domain = "${var.project}.${var.hosted_zone}"
}
