# ---------------------------------------------------------------------------
# Reference to existing S3 bucket for ALB logs
# ---------------------------------------------------------------------------
data "aws_s3_bucket" "alb_logs" {
  bucket = var.alb_logs_bucket_name
}

# ---------------------------------------------------------------------------
# Parse CSV for ALB region Principal
# ---------------------------------------------------------------------------
locals {
  alb_accounts_raw = csvdecode(file("${path.module}/templates/alb_accounts.csv"))
  alb_accounts_map = {
    for row in local.alb_accounts_raw : row["AWS Region ID"] => row["ELB account Principal ID"]
  }
  current_elb_account_id = lookup(local.alb_accounts_map, var.region, "SERVICE_PRINCIPAL")
}

# ---------------------------------------------------------------------------
# S3 Bucket Policy to allow ALB to write logs
# ---------------------------------------------------------------------------
resource "aws_s3_bucket_policy" "alb_logs" {
  bucket = data.aws_s3_bucket.alb_logs.id
  policy = templatefile("${path.module}/templates/s3-alb.json.tpl", {
    bucket_name    = data.aws_s3_bucket.alb_logs.id
    elb_account_id = local.current_elb_account_id
  })
}