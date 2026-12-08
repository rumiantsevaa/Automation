data "aws_route53_zone" "this" {
  name         = var.hosted_zone
  private_zone = false
}

resource "aws_route53_record" "app" {
  # No DNS records when no domains were given or the app has no DNS endpoint.
  for_each = var.outside_of_alb ? toset([]) : toset(local.full_domains)

  zone_id = data.aws_route53_zone.this.zone_id
  name    = each.value
  type    = "A"

  dynamic "alias" {
    for_each = var.cloudfront_ec2 ? [1] : []
    content {
      name                   = aws_cloudfront_distribution.this[0].domain_name
      zone_id                = aws_cloudfront_distribution.this[0].hosted_zone_id
      evaluate_target_health = false
    }
  }

  dynamic "alias" {
    for_each = var.cloudfront_ec2 ? [] : [1]
    content {
      name                   = var.alb_dns_name
      zone_id                = var.alb_zone_id
      evaluate_target_health = true
    }
  }
}
