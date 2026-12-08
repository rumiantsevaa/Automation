resource "aws_route_table" "main_public_rt" {
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.project_name}-${var.env}-public-rt"
  }
}

# Public: 0.0.0.0/0 → Internet Gateway
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.main_public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = var.internet_gateway_id
}

resource "aws_route_table" "main_private_rt" {
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.project_name}-${var.env}-private-rt"
  }
}

# Private: 0.0.0.0/0 → NAT Gateway
resource "aws_route" "private_internet_via_nat" {
  route_table_id         = aws_route_table.main_private_rt.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = var.nat_gateway_id
}

# Route table associations
resource "aws_route_table_association" "rt_assoc_main_subnet_1_private" {
  subnet_id      = var.main_subnet_1_private_id
  route_table_id = aws_route_table.main_private_rt.id
}

resource "aws_route_table_association" "rt_assoc_main_subnet_2_private" {
  subnet_id      = var.main_subnet_2_private_id
  route_table_id = aws_route_table.main_private_rt.id
}

resource "aws_route_table_association" "rt_assoc_main_subnet_3_public" {
  subnet_id      = var.main_subnet_3_public_id
  route_table_id = aws_route_table.main_public_rt.id
}

resource "aws_route_table_association" "rt_assoc_main_subnet_4_public" {
  subnet_id      = var.main_subnet_4_public_id
  route_table_id = aws_route_table.main_public_rt.id
}
