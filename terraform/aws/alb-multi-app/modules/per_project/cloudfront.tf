resource "aws_cloudfront_distribution" "this" {
  count = var.cloudfront_ec2 ? 1 : 0

  enabled             = true
  comment             = "${local.prefix} CloudFront distribution"
  price_class         = "PriceClass_100"
  default_root_object = ""

  origin {
    domain_name = aws_instance.this.public_dns
    origin_id   = "${local.prefix}-ec2"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id       = "${local.prefix}-ec2"
    viewer_protocol_policy = "redirect-to-https"
    compress               = true

    allowed_methods = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods  = ["GET", "HEAD", "OPTIONS"]
    # AWS-managed policies: UseOriginCacheControlHeaders and AllViewer.
    cache_policy_id          = "83da9c7e-98b4-4e11-a168-04f0df8e2c65"
    origin_request_policy_id = "216adef6-5c7f-47e4-b989-5492eafa07d3"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.cloudfront[0].certificate_arn
    minimum_protocol_version = "TLSv1.2_2021"
    ssl_support_method       = "sni-only"
  }

  aliases = local.full_domains

  tags = {
    Name = "${local.prefix}-cloudfront"
  }
}