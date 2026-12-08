# Create VPC
resource "aws_vpc" "main_vpc" {
  cidr_block                       = var.vpc_cidr
  assign_generated_ipv6_cidr_block = false

  tags = {
    Name = "${var.project_name}-${var.env}-vpc"
  }
}

# Create EIP for NAT
resource "aws_eip" "main_eip" {
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-${var.env}-eip"
  }
}

# Create internet gateway
resource "aws_internet_gateway" "main_gw" {
  vpc_id = aws_vpc.main_vpc.id

  tags = {
    Name = "${var.project_name}-${var.env}-gw"
  }
}
