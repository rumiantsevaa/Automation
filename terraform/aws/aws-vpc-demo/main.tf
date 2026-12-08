# VPC (+ Internet Gateway and Elastic IP) comes from the vpc module.
module "vpc" {
  source = "./modules/vpc"

  project_name = var.project_name
  env          = var.env
}

# A single NAT Gateway shared by both private subnets.
# It lives in a public subnet and uses the EIP created in the vpc module.
resource "aws_nat_gateway" "main_nat" {
  allocation_id = module.vpc.eip_id
  subnet_id     = module.subnets.main_subnet_3_public_id

  tags = {
    Name = "${var.project_name}-${var.env}-nat"
  }

  depends_on = [module.vpc]
}
