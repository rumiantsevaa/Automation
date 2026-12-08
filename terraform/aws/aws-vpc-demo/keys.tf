module "keys" {
  source = "./modules/keys"

  project_name = var.project_name
  env          = var.env
}