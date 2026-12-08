The infrastructure is divided into two main module layers:

### 1. **Perma Infra Module** (`modules/perma_infra`)
The shared infrastructure is created once and shared across all applications:

- **VPC**: 10.0.0.0/16 (configurable via `vpc_cidr` variable)
- **Subnets**: Public and private subnets across 3 Availability Zones (a b c)
- **Internet Gateway**: For public internet access
- **NAT Gateway**: For private subnet egress
- **Application Load Balancer (ALB)**: 
  - Shared HTTPS listener with SNI (Server Name Indication) support + dummy SSL cert as placeholder
- Handles traffic for multiple applications using hostname-based routing
  - Access logs stored in specified S3 bucket
- **Security Groups**: Base ALB security group
- **IAM Roles**: Base roles for ALB logging

- `vpc.tf` - VPC, subnets, route tables, IGW, NAT
- `alb.tf` - Application Load Balancer, HTTPS listener
- `s3.tf` - ALB access logs bucket
- `iam.tf` - IAM roles for ALB logging
- `cloudwatch.tf` - CloudWatch Logs for ALB

### 2. **Per Project Module** (`modules/per_project`)
Each application/project gets its own set of resources:

- **EC2 Instance**: Application server (configurable instance type and AMI)
- **Security Group**: Per-project EC2 security group with ALB ingress rules (no SSH / port 22)
- **S3 Bucket**: Project-specific storage with IAM permissions
- **IAM Role & Instance Profile**: EC2 permissions for S3 access, CloudWatch Agent, SSM and SES send (SES policy is attached to every instance)
- **ACM Certificate**: SSL/TLS certificate (with Route53 DNS validation)
- **Route53 DNS Records**: DNS records from declared in main.tf domains
- **ALB Target Group**: Routes traffic to the EC2 instance
- **ALB Listener Rule**: Hostname-based routing (e.g., `myapp.example.com` → instance)
- **CloudWatch Dashboard**: Custom dashboard for EC2 metrics

- `ec2.tf` - EC2 instance and CloudWatch Agent installation
- `alb.tf` - Target group, target attachment, listener rule, SNI certificate
- `s3.tf` - Project-specific S3 bucket
- `iam.tf` - EC2 IAM role with S3, CloudWatch Agent, SSM and SES permissions
- `dns.tf` - Route53 DNS records
- `security_groups.tf` - EC2 security group
- `acm.tf` - ACM certificate and DNS validation
- `cloudwatch.tf` - CloudWatch dashboard
- `variables.tf` - Input variables for per-project resources

---

## Adding a New Server
#### 1. Add a new module block in `main.tf`

```hcl
module "myapp3" {
  source    = "./modules/per_project"
  providers = { aws = aws, aws.us_east_1 = aws.us_east_1 }

  name          = "myapp3"              # App name (lowercase, no spaces)
  env           = var.env               # Inherited from variables
  region        = var.region            # Inherited from variables
  instance_type = "t3.micro"            # EC2 instance type
  ami_id        = "ami-0XXXXXXXXX"      # Ubuntu 24.04 or your preferred AMI
  hosted_zone   = var.hosted_zone       # Domain name (e.g., example.com)
  account_id       = var.account_id
  ses_from_address = var.ses_from_address  # SES send policy is attached to every instance
  domains = [
    "myapp3",
    "api.myapp3",
    "*.myapp3"
  ]

  bucket_exists = false  #  No old bucket exists. New one will be created. 
  
  # If we need to connect an old one bucket - we must state bucket name and region:
  # bucket_exists = true
  # bucket_name   = "myapp-staging-s3-bucket"
  # bucket_region = "us-east-1"
  
  # Reference shared perma_infra infrastructure
  vpc_id             = module.perma_infra.vpc_id
  subnet_id          = module.perma_infra.public_subnet_ids[0]  # Deploy in first AZ
  alb_sg_id          = module.perma_infra.alb_sg_id
  https_listener_arn = module.perma_infra.https_listener_arn
  alb_dns_name       = module.perma_infra.alb_dns_name
  alb_zone_id        = module.perma_infra.alb_zone_id

  depends_on = [module.perma_infra]
}
```

#### 2. Declare a new module block in `outputs.tf` if needed(copy past from existing is ok):

```hcl
output "myapp3" {
value = {
instance_id  = module.myapp3.instance_id
public_ip    = module.myapp3.public_ip
url          = module.myapp3.app_url
s3_bucket    = module.myapp3.s3_bucket_name
}
}
```
#### CloudWatch Metrics
The CloudWatch Agent configuration (`templates/cw_metrics.json.tpl`) collects:

- **CPU Metrics**:
  - `cpu_usage_active`
  - `cpu_usage_steal`

- **Memory Metrics**:
  - `mem_used_percent`

- **Disk Metrics**:
  - `disk_used_percent` (/)

- **Swap Percent**
    - `swap_used_percent`

#### Access to instances
SSH is not used: port 22 is not opened and no key pairs are created.
Connect via AWS Systems Manager Session Manager only (instance role has `AmazonSSMManagedInstanceCore`):

```
aws ssm start-session --target <instance_id>
```
