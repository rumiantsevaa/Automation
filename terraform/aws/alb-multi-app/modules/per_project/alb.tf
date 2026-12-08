# ---------------------------------------------------------------------------
# Target Group for this project's EC2 instance
# Skipped entirely when outside_of_alb or cloudfront_ec2 is true.
# ---------------------------------------------------------------------------
resource "aws_lb_target_group" "this" {
  count = var.outside_of_alb || var.cloudfront_ec2 ? 0 : 1

  name     = "${local.prefix}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/healthz"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 30
    timeout             = 5
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.prefix}-tg"
  }
}

resource "aws_lb_target_group_attachment" "this" {
  count = var.outside_of_alb || var.cloudfront_ec2 ? 0 : 1

  target_group_arn = aws_lb_target_group.this[0].arn
  target_id        = aws_instance.this.id
  port             = 80
}

# ---------------------------------------------------------------------------
# Attach per-project ACM certificate to shared HTTPS listener (SNI)
# ---------------------------------------------------------------------------
resource "aws_lb_listener_certificate" "this" {
  count = var.outside_of_alb || var.cloudfront_ec2 ? 0 : 1

  listener_arn    = var.https_listener_arn
  certificate_arn = aws_acm_certificate_validation.this[0].certificate_arn
}

# ---------------------------------------------------------------------------
# Listener rule: attach to shared HTTPS listener
# Matches: <name>.<hosted_zone> AND *.<name>.<hosted_zone> → this target group
# ---------------------------------------------------------------------------
resource "aws_lb_listener_rule" "this" {
  count = var.outside_of_alb || var.cloudfront_ec2 ? 0 : 1

  listener_arn = var.https_listener_arn

  condition {
    host_header {
      values = local.full_domains
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[0].arn
  }
}
