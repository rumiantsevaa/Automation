resource "aws_iam_role" "this" {
  name = "${local.name_prefix}-role"

  assume_role_policy = templatefile("${path.module}/templates/iam_trust_policy.json.tpl", {})

  tags = {
    Environment = var.env
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy" "s3" {
  name = "${local.name_prefix}-s3-policy"
  role = aws_iam_role.this.id

  policy = templatefile("${path.module}/templates/iam_s3_policy.json.tpl", {
    bucket_arn = aws_s3_bucket.this.arn
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "this" {
  name = "${local.name_prefix}-profile"
  role = aws_iam_role.this.name

  tags = {
    Environment = var.env
    Project     = var.project
    ManagedBy   = "terraform"
  }
}
