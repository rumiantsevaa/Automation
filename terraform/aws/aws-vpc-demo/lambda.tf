module "lambda_stop_ec2" {
  source = "./modules/lambda"

  project_name        = var.project_name
  env                 = var.env
  region              = var.region
  private_instance_id = module.ec2.main_ec2_private_id
}
