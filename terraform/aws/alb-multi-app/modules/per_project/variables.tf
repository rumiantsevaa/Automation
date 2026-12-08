variable "name" {
  description = "Short app/server name, e.g. \"myapp\". Used as prefix for all resources."
  type        = string
}

variable "instance_name" {
  description = "Optional EC2 Name tag override"
  type        = string
  default     = null
}

variable "env" {
  description = "Environment name (e.g. development, staging, prod)"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "hosted_zone" {
  description = "Public Route53 hosted zone name, e.g. example.com"
  type        = string
}

variable "domains" {
  description = "Subdomain prefixes (without hosted_zone). Can be left empty ([]) when outside_of_alb = true and no DNS records are needed."
  type        = list(string)
  default     = []
}

# ---------------------------------------------------------------------------
# ALB bypass
# outside_of_alb = false (default) -> normal path: ACM cert issued, attached
#   to the shared ALB listener, Route53 records created, SG only opens 80
#   (from the shared ALB SG). SSH/port 22 is never opened: use SSM Session Manager.
# outside_of_alb = true  -> app is reached directly on the instance, not via
#   the shared ALB: no ACM cert, no listener rule/target group attachment,
#   no Route53 records, and the SG instead opens 80/443 to anywhere.
# ---------------------------------------------------------------------------
variable "outside_of_alb" {
  description = "If true, skip ACM/ALB/DNS wiring for this app and open 80, 443 directly on the instance SG instead."
  type        = bool
  default     = false
}

variable "cloudfront_ec2" {
  description = "If true, serve the EC2 instance through CloudFront with a us-east-1 ACM certificate."
  type        = bool
  default     = false
}

variable "aws_rekognition" {
  description = "Attach AmazonRekognitionReadOnlyAccess to the EC2 instance role."
  type        = bool
  default     = false
}

variable "additional_ingress_rules" {
  description = "Additional IPv4 ingress rules for the EC2 security group."
  type = list(object({
    description = string
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

# ---------------------------------------------------------------------------
# S3 Bucket Configuration
# bucket_exists = false -> module creates a new bucket (default)
# bucket_exists = true  -> module uses an existing bucket, bucket_name is required
# ---------------------------------------------------------------------------

variable "bucket_exists" {
  description = "Whether to use an existing S3 bucket (true) or create a new one (false)"
  type        = bool
  default     = false
}

variable "bucket_name" {
  description = "Name of an existing S3 bucket. Required if bucket_exists = true."
  type        = string
  default     = null

  validation {
    condition     = !var.bucket_exists || var.bucket_name != null
    error_message = "bucket_name must be set when bucket_exists = true."
  }
}

variable "bucket_region" {
  description = "Region of the existing S3 bucket. Required if bucket_exists = true."
  type        = string
  default     = null
}

variable "block_public_policy" {
  description = "Whether to block public bucket policies on newly created S3 buckets"
  type        = bool
  default     = true
}

variable "restrict_public_buckets" {
  description = "Whether to restrict public bucket access on newly created S3 buckets"
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------------
# Shared/base infra
# ---------------------------------------------------------------------------

variable "vpc_id" {
  description = "VPC ID from the perma_infra module"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID to launch the EC2 instance in (from the perma_infra module's public subnets)"
  type        = string
}

variable "alb_sg_id" {
  description = "Shared ALB security group ID, from the perma_infra module"
  type        = string
}

variable "https_listener_arn" {
  description = "Shared HTTPS listener ARN, from the perma_infra module"
  type        = string
}

variable "alb_dns_name" {
  description = "Shared ALB DNS name, from the perma_infra module"
  type        = string
}

variable "alb_zone_id" {
  description = "Shared ALB hosted zone ID, from the perma_infra module"
  type        = string
}

locals {
  prefix   = "${var.name}-${var.env}"
  domain   = "${var.name}.${var.hosted_zone}"
  # Determine which S3 bucket to use
  s3_bucket_name  = var.bucket_exists ? var.bucket_name : aws_s3_bucket.this[0].bucket
  s3_bucket_arn   = var.bucket_exists ? "arn:aws:s3:::${var.bucket_name}" : aws_s3_bucket.this[0].arn
  full_domains    = [for d in var.domains : "${d}.${var.hosted_zone}"]
  primary_domain  = length(local.full_domains) > 0 ? local.full_domains[0] : null
  san_domains     = length(local.full_domains) > 1 ? slice(local.full_domains, 1, length(local.full_domains)) : []
  ses_local_part  = split("@", var.ses_from_address)[0]
  ses_domain      = split("@", var.ses_from_address)[1]
  ses_policy_name = "ses-${local.ses_local_part}-role-policy"
}

# ---------------------------------------------------------------------------
# SES configuration (SES send policy is attached to every instance role)
# ---------------------------------------------------------------------------

variable "ses_from_address" {
  description = "Verified SES sender address used in the instance role SES policy (e.g. no-reply@example.com)"
  type        = string
}

variable "ses_configuration_set" {
  description = "SES configuration set name"
  type        = string
  default     = "my-first-configuration-set"
}

variable "account_id" {
  description = "AWS account ID (from root variables)"
  type        = string
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 30
}