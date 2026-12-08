output "key_pair_name" {
  value       = aws_key_pair.ec2_key.key_name
  description = "Name of the EC2 key pair"
}

output "private_key_path" {
  value       = local_sensitive_file.private_key.filename
  description = "Path to the private key file"
  sensitive   = true
}
