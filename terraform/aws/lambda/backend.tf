# -----------------------------------------------------------------------------
# Remote state backend — Cloudflare R2 (S3-compatible API)
# -----------------------------------------------------------------------------
# R2 exposes an S3-compatible endpoint, so the Terraform "s3" backend can be
# pointed at it directly. Credentials are R2 API token access/secret keys,
# supplied via env vars (AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY) or
# `terraform init -backend-config=...` — do not hardcode them here.
#
# NOTE: R2 does not support DynamoDB-style locking, and as of writing it does
# not reliably support the S3-native conditional-write locking Terraform 1.10+
# offers (use_lockfile). If concurrent applies are a concern, layer external
# locking (e.g. a CI job queue / mutex) rather than relying on backend locking.
# -----------------------------------------------------------------------------

terraform {
  backend "s3" {
    bucket = "ec2-scheduler-tfstate"
    key    = "ec2-scheduler/terraform.tfstate"
    region = "auto" # R2 ignores region but the field is required

    endpoints = {
      s3 = "https://<YOUR_ACCOUNT_ID>.r2.cloudflarestorage.com"
    }

    skip_credentials_validation = true
    skip_region_validation       = true
    skip_requesting_account_id   = true
    skip_metadata_api_check      = true
    skip_s3_checksum             = true
    use_path_style                = true
  }
}
