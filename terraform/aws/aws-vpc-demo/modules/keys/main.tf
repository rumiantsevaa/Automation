# Generates private and public keys in memory using the ED25519 algorithm.
resource "tls_private_key" "ec2_key" {
  algorithm = "ED25519"
}

# Takes the public portion of the generated key and uploads it to AWS.
resource "aws_key_pair" "ec2_key" {
  key_name   = "${var.project_name}-${var.env}-ec2-key"
  public_key = tls_private_key.ec2_key.public_key_openssh

  tags = {
    Name = "${var.project_name}-${var.env}-ec2-key"
  }
}

# local_sensitive_file saves the private key locally
resource "local_sensitive_file" "private_key" {
  content              = tls_private_key.ec2_key.private_key_openssh
  filename             = "${path.module}/${var.project_name}-${var.env}-ec2-key.pem"
  file_permission      = "0600"
  directory_permission = "0700"
}
