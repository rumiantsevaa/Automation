module "route_tables" {
  source = "./modules/route-tables"

  project_name             = var.project_name
  env                      = var.env
  vpc_id                   = module.vpc.vpc_id
  internet_gateway_id      = module.vpc.internet_gateway_id
  nat_gateway_id           = aws_nat_gateway.main_nat.id
  main_subnet_1_private_id = module.subnets.main_subnet_1_private_id
  main_subnet_2_private_id = module.subnets.main_subnet_2_private_id
  main_subnet_3_public_id  = module.subnets.main_subnet_3_public_id
  main_subnet_4_public_id  = module.subnets.main_subnet_4_public_id
}
