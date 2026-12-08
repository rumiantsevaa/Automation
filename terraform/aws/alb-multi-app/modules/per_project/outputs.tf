output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "EC2 public IP"
  value       = aws_instance.this.public_ip
}

output "app_url" {
  description = "URL for this app (direct http to the instance when outside_of_alb = true, otherwise https via the shared ALB)"
  value       = var.outside_of_alb ? "http://${aws_instance.this.public_ip}" : "https://${local.primary_domain}"
}

output "domains" {
  value = local.full_domains
}

# ---------------------------------------------------------------------------
# ALB outputs
# ---------------------------------------------------------------------------
output "alb_dns_name" {
  description = "Shared ALB DNS name"
  value       = var.alb_dns_name
}

output "alb_zone_id" {
  description = "Shared ALB hosted zone ID (for Route53 alias records)"
  value       = var.alb_zone_id
}


# ---------------------------------------------------------------------------
# Certificates
# ---------------------------------------------------------------------------
output "acm_certificate_arn" {
  description = "Validated ACM certificate ARN (null when outside_of_alb = true)"
  value       = one(aws_acm_certificate_validation.this[*].certificate_arn)
}

# ---------------------------------------------------------------------------
# S3 & IAM
# ---------------------------------------------------------------------------
output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = local.s3_bucket_name
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = local.s3_bucket_arn
}

output "iam_role_name" {
  description = "IAM role name"
  value       = aws_iam_role.ec2_s3.name
}

output "iam_instance_profile" {
  description = "IAM instance profile name"
  value       = aws_iam_instance_profile.ec2_s3.name
}

output "target_group_arn" {
  description = "ALB target group ARN (null when outside_of_alb = true)"
  value       = one(aws_lb_target_group.this[*].arn)
}
