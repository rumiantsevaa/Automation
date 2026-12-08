#  Export the SG resources so other parts of the module can reference them (i.g. ec2.tf).
output "main_ec2_public_sg" {
  value       = aws_security_group.main_ec2_public_sg
  description = "Security group for public EC2"
}

output "main_ec2_private_sg" {
  value       = aws_security_group.main_ec2_private_sg
  description = "Security group for private EC2"
}
