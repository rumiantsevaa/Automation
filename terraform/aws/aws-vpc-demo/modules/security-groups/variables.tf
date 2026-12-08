variable "project_name" {
  type = string
}

variable "env" {
  type = string
}

variable "main_vpc_id" {
  type = string
}

variable "allowed_ssh_cidrs" {
  description = "List of CIDR blocks allowed to SSH into public EC2 (set in terraform.tfvars)"
  type        = list(string)
}
