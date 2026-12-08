# Security Group for public EC2
resource "aws_security_group" "main_ec2_public_sg" {
  name        = "${var.project_name}-${var.env}-public-ec2-sg"
  description = "EC2 security group"
  vpc_id      = var.main_vpc_id

  tags = {
    Name = "${var.project_name}-${var.env}-public-ec2-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "main_ssh_sg_rule" {
  for_each = toset(var.allowed_ssh_cidrs)

  security_group_id = aws_security_group.main_ec2_public_sg.id
  description       = "SSH from allowed IP"
  from_port         = 22 # target port range on the server
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_ingress_rule" "main_http_sg_rule" {
  security_group_id = aws_security_group.main_ec2_public_sg.id
  description       = "HTTP from anywhere"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "main_https_sg_rule" {
  security_group_id = aws_security_group.main_ec2_public_sg.id
  description       = "HTTPS from anywhere"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "main_all_outbound_sg_rule" {
  security_group_id = aws_security_group.main_ec2_public_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# ──────────────────────────────────────────────────────────────────────────────
# Security Group for private EC2

resource "aws_security_group" "main_ec2_private_sg" {
  name        = "${var.project_name}-${var.env}-private-ec2-sg"
  description = "Private EC2 security group"
  vpc_id      = var.main_vpc_id

  tags = {
    Name = "${var.project_name}-${var.env}-private-ec2-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "main_ec2_private_from_public_proxy_sg_rule" {
  security_group_id            = aws_security_group.main_ec2_private_sg.id
  description                  = "Allow HTTP/APP port only from public reverse proxy EC2"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.main_ec2_public_sg.id
}

resource "aws_vpc_security_group_ingress_rule" "main_ec2_private_from_public_ssh_sg_rule" {
  security_group_id            = aws_security_group.main_ec2_private_sg.id
  description                  = "Allow SSH port only from public reverse proxy EC2"
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.main_ec2_public_sg.id
}

resource "aws_vpc_security_group_egress_rule" "main_ec2_private_all_outbound_sg_rule" {
  security_group_id = aws_security_group.main_ec2_private_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}