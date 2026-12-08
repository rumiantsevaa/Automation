# ---------------------------------------------------------------------------
# ALB Logging IAM Role and Policy
# ---------------------------------------------------------------------------

# IAM role for ALB to write logs to S3
resource "aws_iam_role" "alb_logging" {
  name        = "${local.common_prefix}-alb-logging-role"
  description = "Role for ALB to write access logs to S3"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "elasticloadbalancing.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${local.common_prefix}-alb-logging-role"
  }
}

# IAM policy to allow ALB to write to S3
resource "aws_iam_role_policy" "alb_logging" {
  name = "${local.common_prefix}-alb-logging-policy"
  role = aws_iam_role.alb_logging.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject"
        ]
        Resource = "arn:aws:s3:::${var.alb_logs_bucket_name}/${var.alb_logs_prefix}/*"
      }
    ]
  })
}
