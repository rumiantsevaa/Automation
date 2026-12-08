module "subnets" {
  source = "./modules/subnets"

  project_name = var.project_name
  env          = var.env
  main_vpc_id  = module.vpc.vpc_id
  region       = var.region
}