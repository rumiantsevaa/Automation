# ---------------------------------------------------------------------------
# Shared ALB — common_prefix
# ---------------------------------------------------------------------------
resource "aws_lb" "this" {
  name               = "${local.common_prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id

  access_logs {
    bucket  = var.alb_logs_bucket_name
    prefix  = var.alb_logs_prefix
    enabled = true
  }

  tags = {
    Name = "${local.common_prefix}-alb"
  }

  depends_on = [aws_s3_bucket_policy.alb_logs]
}

# ---------------------------------------------------------------------------
# Placeholder self-signed certificate.
# ---------------------------------------------------------------------------
resource "tls_private_key" "placeholder" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "placeholder" {
  private_key_pem = tls_private_key.placeholder.private_key_pem

  subject {
    common_name  = "${local.common_prefix}.invalid"
    organization = "placeholder"
  }

  validity_period_hours = 8760 # 1 year
  allowed_uses          = ["key_encipherment", "digital_signature", "server_auth"]
}

resource "aws_acm_certificate" "placeholder" {
  private_key      = tls_private_key.placeholder.private_key_pem
  certificate_body = tls_self_signed_cert.placeholder.cert_pem

  tags = {
    Name = "${local.common_prefix}-alb-placeholder-cert"
  }
}

# ---------------------------------------------------------------------------
# HTTP → HTTPS redirect
# ---------------------------------------------------------------------------
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# ---------------------------------------------------------------------------
# Shared HTTPS listener — default 404, real certs attached via SNI by per_project modules
# ---------------------------------------------------------------------------
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"

  certificate_arn = aws_acm_certificate.placeholder.arn

  default_action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }
}
