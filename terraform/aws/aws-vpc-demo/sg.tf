module "security_groups" {
  source = "./modules/security-groups"

  project_name      = var.project_name
  env               = var.env
  main_vpc_id       = module.vpc.vpc_id
  allowed_ssh_cidrs = var.allowed_ssh_cidrs
}
