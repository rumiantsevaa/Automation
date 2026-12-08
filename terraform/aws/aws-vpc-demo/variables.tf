variable "project_name" {
  type        = string
  description = "Short project name, used as a prefix for resource names"
  default     = "demo"
}

variable "env" {
  type        = string
  description = "Environment name (dev, test, prod, ...)"
  default     = "dev"
}

variable "region" {
  type        = string
  description = "AWS region to deploy into"
  default     = "us-east-2"
}

variable "managed_by" {
  type        = string
  description = "Value of the Managed_by default tag"
  default     = "Terraform"
}

# ----------------------------------------------------------------------------
# EC2
# ----------------------------------------------------------------------------

variable "ec2_ami_id" {
  type        = string
  description = "AMI ID for both instances. Must be Ubuntu/Debian-based (user_data uses apt) and exist in the chosen region"
}

variable "ec2_instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed to SSH into the public instance, e.g. [\"203.0.113.10/32\"]"
}
