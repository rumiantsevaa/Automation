output "private_ec2_private_ip" {
  description = "Private IP of the private EC2"
  value       = module.ec2.main_ec2_private_private_ip
}

output "public_ec2_private_ip" {
  description = "Private IP of the proxy / public EC2"
  value       = module.ec2.main_ec2_public_private_ip
}

output "public_ec2_public_ip" {
  description = "Public IP of the proxy / public EC2"
  value       = module.ec2.main_ec2_public_public_ip
}

# ----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR"
  value       = module.vpc.vpc_cidr
}

# ----------------------------------------------------------------------------

output "public_subnets" {
  description = "Public subnets: CIDR and ID"
  value = {
    for pair in [
      { cidr = module.subnets.main_subnet_3_public_cidr, id = module.subnets.main_subnet_3_public_id },
      { cidr = module.subnets.main_subnet_4_public_cidr, id = module.subnets.main_subnet_4_public_id }
    ] : pair.cidr => pair.id
  }
}

output "private_subnets" {
  description = "Private subnets: CIDR and ID"
  value = {
    for pair in [
      { cidr = module.subnets.main_subnet_1_private_cidr, id = module.subnets.main_subnet_1_private_id },
      { cidr = module.subnets.main_subnet_2_private_cidr, id = module.subnets.main_subnet_2_private_id }
    ] : pair.cidr => pair.id
  }
}