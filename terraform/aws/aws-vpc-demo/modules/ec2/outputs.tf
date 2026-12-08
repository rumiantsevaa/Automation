output "main_ec2_public_id" {
  value = aws_instance.main_ec2_public.id
}

output "main_ec2_public_private_ip" {
  value = aws_instance.main_ec2_public.private_ip
}

output "main_ec2_public_public_ip" {
  value = aws_instance.main_ec2_public.public_ip
}

output "main_ec2_private_id" {
  value = aws_instance.main_ec2_private.id
}

output "main_ec2_private_private_ip" {
  value = aws_instance.main_ec2_private.private_ip
}
