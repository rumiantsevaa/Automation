# Base ASG + ALB stack

`terraform apply` creates:

- Custom VPC: 3 public subnets (ALB only) + 3 private subnets (instances),
  one AZ each (10.0.0.0/19, 10.0.32.0/19, 10.0.64.0/19 public;
  10.0.96.0/19, 10.0.128.0/19, 10.0.160.0/19 private). **Zonal NAT** — a
  separate EIP + NAT Gateway per AZ, so each private subnet routes out
  through the NAT Gateway in its own AZ rather than a single shared one.
- ACM certificate (DNS-validated via Route53) for the app domain
- ALB (public subnets): HTTP:80 → redirect to HTTPS:443, HTTPS:443 (ACM
  cert) → Target Group → **Auto Scaling Group** (private subnets)
- ASG scaling policy: target tracking on **average EC2 CPU utilization = 80%**
- IAM Role + Instance Profile giving the instance access to its own S3 bucket
- S3 bucket (private, versioned)
- Route53 A-alias record → ALB

No SSH access at all: use SSM.

## Layout

```
.
├── providers.tf
├── variables.tf
├── vpc.tf
├── security_groups.tf
├── acm.tf
├── alb.tf
├── asg.tf
├── iam.tf
├── s3.tf
├── dns.tf
├── outputs.tf
├── templates/
│   ├── user_data.sh.tpl
│   ├── iam_trust_policy.json.tpl
│   └── iam_s3_policy.json.tpl
└── terraform.tfvars.example
```

## `templates/user_data.sh.tpl`

Its only job is setting the hostname to `<project>-<env>-<instance-id>`.
Nothing else — no nginx, no agents, no packages. Whatever runs your app on
`127.0.0.1:<app_port>` is out of scope here (baked into the AMI, or handled
by your own deploy step).

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```
