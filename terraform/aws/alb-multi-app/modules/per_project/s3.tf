# ---------------------------------------------------------------------------
# Per-app S3 bucket (created only if bucket_exists = false in main.tf module call)
#   Preferred name : {name}-{env}-s3-bucket
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "this" {
  count  = var.bucket_exists ? 0 : 1
  bucket = "${local.prefix}-s3-bucket"

  tags = {
    Name        = "${local.prefix}-s3-bucket"
    Environment = var.env
    Server      = var.name
    ManagedBy   = "terraform"
  }

  lifecycle {
    prevent_destroy = false
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  count  = var.bucket_exists ? 0 : 1
  bucket = aws_s3_bucket.this[0].id

  block_public_acls       = true
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = true
  restrict_public_buckets = var.restrict_public_buckets
}

resource "aws_s3_bucket_versioning" "this" {
  count  = var.bucket_exists ? 0 : 1
  bucket = aws_s3_bucket.this[0].id
  versioning_configuration { status = "Disabled" }
}
