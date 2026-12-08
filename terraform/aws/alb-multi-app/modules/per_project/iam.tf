resource "aws_iam_role" "ec2_s3" {
  name        = "${local.prefix}-instance-role"
  description = "${var.env} EC2 access to S3 + CloudWatch Agent + SSM + SES"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = {
    Environment = var.env
    Server      = var.name
    Service     = "s3-cloudwatch-ses"
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy" "ec2_s3" {
  name = "${local.prefix}-instance-role-policy-s3"
  role = aws_iam_role.ec2_s3.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ObjectOperations"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:DeleteObjectVersion",
        ]
        Resource = "${local.s3_bucket_arn}/*"
      },
      {
        Sid    = "BucketListing"
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:ListBucketVersions",
          "s3:GetBucketLocation",
        ]
        Resource = local.s3_bucket_arn
      },
    ]
  })
}

# ====================== CloudWatch Agent Permissions ======================
resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = aws_iam_role.ec2_s3.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# ====================== SSM Permissions (Session Manager / console connect) ======================
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_s3.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "rekognition_read_only" {
  count = var.aws_rekognition ? 1 : 0

  role       = aws_iam_role.ec2_s3.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRekognitionReadOnlyAccess"
}

resource "aws_iam_instance_profile" "ec2_s3" {
  name = "${local.prefix}-profile-s3"
  role = aws_iam_role.ec2_s3.name

  tags = {
    Environment = var.env
    Server      = var.name
    ManagedBy   = "terraform"
  }
}
# ====================== SES Send Permissions (attached to every instance) ======================
resource "aws_iam_role_policy" "ses" {
  name = local.ses_policy_name
  role = aws_iam_role.ec2_s3.id

  policy = templatefile("${path.module}/templates/ses_role_policy.json.tpl", {
    from_address   = var.ses_from_address
    identity_arn   = "arn:aws:ses:${var.region}:${var.account_id}:identity/${local.ses_domain}"
    config_set_arn = "arn:aws:ses:${var.region}:${var.account_id}:configuration-set/${var.ses_configuration_set}"
  })
}