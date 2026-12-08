# ---------------------------------------------------------------------------
# EC2 Security Group — HTTP from the selected edge only (no SSH, access via SSM Session Manager)
# ---------------------------------------------------------------------------
data "aws_ec2_managed_prefix_list" "cloudfront_origin_facing" {
  count = var.cloudfront_ec2 ? 1 : 0
  name  = "com.amazonaws.global.cloudfront.origin-facing"
}

resource "aws_security_group" "ec2" {
  name        = "${local.prefix}-ec2-sg"
  description = "SG for EC2 instance ${var.name}"
  vpc_id      = var.vpc_id

  # Default path: only the shared ALB can reach this instance on 80.
  dynamic "ingress" {
    for_each = var.outside_of_alb || var.cloudfront_ec2 ? [] : [1]
    content {
      description     = "HTTP from shared ALB"
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      security_groups = [var.alb_sg_id]
    }
  }

  # CloudFront path: only CloudFront origin-facing addresses can reach port 80.
  dynamic "ingress" {
    for_each = var.cloudfront_ec2 ? [1] : []
    content {
      description     = "HTTP from CloudFront"
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront_origin_facing[0].id]
    }
  }

  # outside_of_alb path: instance is reached directly, open 80 + 443 to anyone.
  dynamic "ingress" {
    for_each = var.outside_of_alb ? [80, 443] : []
    content {
      description = "Public port ${ingress.value} (outside ALB)"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  dynamic "ingress" {
    for_each = var.additional_ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.prefix}-ec2-sg"
  }
}

