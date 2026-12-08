module "ec2" {
  source = "./modules/ec2"

  project_name      = var.project_name
  env               = var.env
  ami_id            = var.ec2_ami_id
  instance_type     = var.ec2_instance_type
  public_subnet_id  = module.subnets.main_subnet_3_public_id
  private_subnet_id = module.subnets.main_subnet_1_private_id
  public_sg_id      = module.security_groups.main_ec2_public_sg.id
  private_sg_id     = module.security_groups.main_ec2_private_sg.id
  key_name          = module.keys.key_pair_name
}
