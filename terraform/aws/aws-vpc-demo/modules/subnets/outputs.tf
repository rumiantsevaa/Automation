output "main_subnet_1_private_id" {
  value       = aws_subnet.main_subnet_1_private.id
  description = "Private Subnet ID - subnet-1"
}

output "main_subnet_1_private_cidr" {
  value       = aws_subnet.main_subnet_1_private.cidr_block
  description = "Private Subnet CIDR - subnet-1"
}

output "main_subnet_2_private_id" {
  value       = aws_subnet.main_subnet_2_private.id
  description = "Private Subnet ID - subnet-2"
}

output "main_subnet_2_private_cidr" {
  value       = aws_subnet.main_subnet_2_private.cidr_block
  description = "Private Subnet CIDR - subnet-2"
}

output "main_subnet_3_public_id" {
  value       = aws_subnet.main_subnet_3_public.id
  description = "Public Subnet ID - subnet-3"
}

output "main_subnet_3_public_cidr" {
  value       = aws_subnet.main_subnet_3_public.cidr_block
  description = "Public Subnet CIDR - subnet-3"
}

output "main_subnet_4_public_id" {
  value       = aws_subnet.main_subnet_4_public.id
  description = "Public Subnet ID - subnet-4"
}

output "main_subnet_4_public_cidr" {
  value       = aws_subnet.main_subnet_4_public.cidr_block
  description = "Public Subnet CIDR - subnet-4"
}
