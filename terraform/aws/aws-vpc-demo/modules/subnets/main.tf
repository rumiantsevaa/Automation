resource "aws_subnet" "main_subnet_1_private" {
  vpc_id                  = var.main_vpc_id
  cidr_block              = "10.0.0.0/18"
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.env}-subnet-1-private"
  }
}

resource "aws_subnet" "main_subnet_2_private" {
  vpc_id                  = var.main_vpc_id
  cidr_block              = "10.0.64.0/18"
  availability_zone       = "${var.region}b"
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.env}-subnet-2-private"
  }
}

resource "aws_subnet" "main_subnet_3_public" {
  vpc_id                  = var.main_vpc_id
  cidr_block              = "10.0.128.0/18"
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.env}-subnet-3-public"
  }
}

resource "aws_subnet" "main_subnet_4_public" {
  vpc_id                  = var.main_vpc_id
  cidr_block              = "10.0.192.0/18"
  availability_zone       = "${var.region}b"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.env}-subnet-4-public"
  }
}
