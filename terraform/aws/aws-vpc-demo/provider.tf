terraform {
  required_version = ">= 1.10" # use_lockfile for the S3 backend needs 1.10+

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}

# Credentials are taken from the standard AWS sources
# (environment variables, ~/.aws/credentials, SSO, ...).
# To pin a profile, use `export AWS_PROFILE=<name>`.
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Env        = var.env
      Managed_by = var.managed_by
      Project    = var.project_name
    }
  }
}
