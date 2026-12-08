# =============================================================================
# Shared resources: created once regardless of how many apps/projects exist.
#   VPC, public/private subnets (3 AZs), IGW, NAT, route tables,
#   shared ALB logs bucket policy
# =============================================================================
module "perma_infra" {
  source = "./modules/perma_infra"

  region               = var.region
  env                  = var.env
  vpc_cidr             = var.vpc_cidr
  alb_logs_bucket_name = var.alb_logs_bucket_name
}
