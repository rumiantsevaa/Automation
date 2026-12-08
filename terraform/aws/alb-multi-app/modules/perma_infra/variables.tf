terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.52"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "env" {
  description = "Environment name (e.g. development, staging, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "alb_logs_bucket_name" {
  description = "S3 bucket name for ALB access logs (e.g., terraform state bucket)"
  type        = string
}

variable "alb_logs_prefix" {
  description = "S3 prefix for ALB access logs within the bucket (e.g., alb-logs)"
  type        = string
  default     = "alb-logs"
}

locals {
  common_prefix = var.env
  az_suffixes   = ["a", "b", "c"]
  azs           = [for s in local.az_suffixes : "${var.region}${s}"]

  public_subnet_cidrs = [
    cidrsubnet(var.vpc_cidr, 4, 0), # 10.0.0.0/20
    cidrsubnet(var.vpc_cidr, 4, 1), # 10.0.16.0/20
    cidrsubnet(var.vpc_cidr, 4, 2), # 10.0.32.0/20
  ]

  private_subnet_cidrs = [
    cidrsubnet(var.vpc_cidr, 4, 8),  # 10.0.128.0/20
    cidrsubnet(var.vpc_cidr, 4, 9),  # 10.0.144.0/20
    cidrsubnet(var.vpc_cidr, 4, 10), # 10.0.160.0/20
  ]
}
