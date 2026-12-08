output "vpc_id" {
  value       = aws_vpc.main_vpc.id
  description = "VPC ID"
}

output "vpc_cidr" {
  value       = aws_vpc.main_vpc.cidr_block
  description = "VPC CIDR block"
}

output "internet_gateway_id" {
  value       = aws_internet_gateway.main_gw.id
  description = "Internet Gateway ID"
}

output "eip_id" {
  value       = aws_eip.main_eip.id
  description = "Elastic IP ID for NAT Gateway"
}
