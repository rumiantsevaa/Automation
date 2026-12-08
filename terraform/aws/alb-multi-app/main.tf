# =============================================================================
# Per-app/project resources (modules/per_project).
# Each block creates: EC2 instance (+ CloudWatch/SSM via user_data), EC2 SG
# (no SSH / port 22 - access via SSM Session Manager only), S3 bucket + IAM
# role/instance profile (S3, CloudWatch Agent, SSM, SES send), ACM cert + DNS
# validation, Route53 apex/wildcard records, ALB target group + SNI cert +
# listener rule on the shared listener, and a per-app CloudWatch dashboard.
# =============================================================================

# App: app1
module "app1" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app1"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app1",
    "api.app1",
    "*.app1"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app2
module "app2" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app2"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app2",
    "www.app2"
  ]

  bucket_exists = true
  bucket_name   = "app2-staging-s3-bucket"
  bucket_region = "us-east-1"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app3
module "app3" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app3"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app3",
    "*.app3"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app4
module "app4" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app4"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app4",
    "*.app4"
  ]

  bucket_exists = true
  bucket_name   = "app4-staging-s3-bucket"
  bucket_region = "eu-west-2"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app5-dev
module "app5-dev" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app5"
  env           = "development"
  region        = var.region
  instance_type = "t3.medium"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "dev.app5",
    "api.dev.app5"
  ]

  bucket_exists           = false
  block_public_policy     = false
  restrict_public_buckets = false
  aws_rekognition         = true

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app5
module "app5" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app5"
  env           = var.env
  region        = var.region
  instance_type = "m5.xlarge"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains     = [] # left empty: no DNS records for this app

  outside_of_alb = true # not behind the shared ALB: no ACM cert, no target group/listener rule, no DNS. SG opens 80/443 to anywhere instead.

  additional_ingress_rules = [{
    description = "MySQL/Aurora from 203.0.113.10"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["203.0.113.10/32"]
  }]
  aws_rekognition = true

  bucket_exists           = false
  block_public_policy     = false
  restrict_public_buckets = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app6
module "app6" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app6"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app6",
    "api.app6"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app7
module "app7" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app7"
  env           = var.env
  region        = var.region
  instance_type = "t3.medium"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app7",
    "*.app7"
  ]

  cloudfront_ec2 = true

  bucket_exists = true
  bucket_name   = "app7-staging-s3-bucket"
  bucket_region = "eu-west-2"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app8
module "app8" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app8"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app8",
    "*.app8"
  ]

  bucket_exists = true
  bucket_name   = "app8-staging-s3-bucket"
  bucket_region = "eu-west-2"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app9
module "app9" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app9"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app9",
    "*.app9"
  ]

  bucket_exists = true
  bucket_name   = "app9-staging-s3-bucket"
  bucket_region = "eu-west-2"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app9-dev
module "app9-dev" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app9"
  env           = "development"
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "dev.app9",
    "*.dev.app9"
  ]

  bucket_exists = true
  bucket_name   = "app9-development-s3-bucket"
  bucket_region = "eu-west-2"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app10
module "app10" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app10"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app10",
    "*.app10"
  ]

  bucket_exists = true
  bucket_name   = "app10-staging-s3-bucket"
  bucket_region = "eu-west-2"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app11
module "app11" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app11"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app11",
    "api.app11"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app12
module "app12" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app12"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"
  root_volume_size = 40

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app12",
    "*.app12"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app13
module "app13" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app13"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app13",
    "*.app13"
  ]

  bucket_exists = true
  bucket_name   = "app13-staging-s3-bucket"
  bucket_region = "eu-west-2"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app13-dev
module "app13-dev" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app13"
  env           = "development"
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "dev-app13",
    "*.dev-app13"
  ]

  bucket_exists = true
  bucket_name   = "app13-development-s3-bucket"
  bucket_region = "eu-west-2"

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app15-staging
module "app15-staging" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app15"
  instance_name = "app15-development"
  env           = "staging"
  region        = var.region
  instance_type = "m5.large"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"
  root_volume_size = 40

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app15",
    "*.app15"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app16
module "app16" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app16"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app16",
    "*.app16"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app17-dev
module "app17-dev" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app17"
  env           = "development"
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "dev-app17",
    "*.dev-app17"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app18
module "app18" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app18"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app18",
    "*.app18"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}

# App: app19
module "app19" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "app19"
  env           = var.env
  region        = var.region
  instance_type = "t3.small"
  ami_id        = "ami-xxxxxxxxxxxxxxxxx"

  account_id       = var.account_id
  ses_from_address = var.ses_from_address

  hosted_zone = var.hosted_zone
  domains = [
    "app19",
    "*.app19"
  ]

  bucket_exists = false

  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  # No start until the whole shared/perma_infra infra is up.
  depends_on = [module.perma_infra]
}
