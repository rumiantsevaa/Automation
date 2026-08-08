output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "alb_dns_name" {
  value = aws_lb.this.dns_name
}

output "asg_name" {
  value = aws_autoscaling_group.this.name
}

output "target_group_arn" {
  value = aws_lb_target_group.this.arn
}

output "app_url" {
  value = "https://${local.domain}"
}

output "acm_certificate_arn" {
  value = aws_acm_certificate_validation.this.certificate_arn
}

output "s3_bucket_name" {
  value = aws_s3_bucket.this.bucket
}

output "iam_role_name" {
  value = aws_iam_role.this.name
}

output "iam_instance_profile_name" {
  value = aws_iam_instance_profile.this.name
}
