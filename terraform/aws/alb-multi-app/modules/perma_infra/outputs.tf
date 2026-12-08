output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs (a, b, c)"
  value       = aws_subnet.public[*].id
}

output "public_subnet_cidrs" {
  description = "List of public subnet CIDRs"
  value       = aws_subnet.public[*].cidr_block
}

output "private_subnet_ids" {
  description = "List of private subnet IDs (a, b, c)"
  value       = aws_subnet.private[*].id
}

output "private_subnet_cidrs" {
  description = "List of private subnet CIDRs"
  value       = aws_subnet.private[*].cidr_block
}

output "alb_arn" {
  description = "Shared ALB ARN"
  value       = aws_lb.this.arn
}

output "alb_arn_suffix" {
  description = "Shared ALB ARN suffix (for CloudWatch metrics)"
  value       = aws_lb.this.arn_suffix
}

output "alb_dns_name" {
  description = "Shared ALB DNS name"
  value       = aws_lb.this.dns_name
}

output "alb_zone_id" {
  description = "Shared ALB hosted zone ID (for Route53 alias records)"
  value       = aws_lb.this.zone_id
}

output "alb_sg_id" {
  description = "Shared ALB security group ID"
  value       = aws_security_group.alb.id
}

output "https_listener_arn" {
  description = "ARN of the shared HTTPS listener"
  value       = aws_lb_listener.https.arn
}

output "http_listener_arn" {
  description = "ARN of the shared HTTP (redirect) listener"
  value       = aws_lb_listener.http.arn
}

output "common_prefix" {
  description = "Shared resource name prefix (= env)"
  value       = local.common_prefix
}
