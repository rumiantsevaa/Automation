resource "aws_acm_certificate" "this" {
  # No cert issued when the app sits outside the shared ALB.
  count = var.outside_of_alb || var.cloudfront_ec2 ? 0 : 1

  domain_name               = local.primary_domain
  subject_alternative_names = local.san_domains
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.prefix}-cert"
  }
}

resource "aws_route53_record" "cert_validation" {
  for_each = var.outside_of_alb || var.cloudfront_ec2 ? toset([]) : toset(local.full_domains)
  zone_id  = data.aws_route53_zone.this.zone_id

  name = one([
    for dvo in aws_acm_certificate.this[0].domain_validation_options :
    dvo.resource_record_name if dvo.domain_name == each.value
  ])
  type = one([
    for dvo in aws_acm_certificate.this[0].domain_validation_options :
    dvo.resource_record_type if dvo.domain_name == each.value
  ])
  records = [one([
    for dvo in aws_acm_certificate.this[0].domain_validation_options :
    dvo.resource_record_value if dvo.domain_name == each.value
  ])]

  ttl             = 300
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "this" {
  count = var.outside_of_alb || var.cloudfront_ec2 ? 0 : 1

  certificate_arn = aws_acm_certificate.this[0].arn
  validation_record_fqdns = distinct([
    for r in aws_route53_record.cert_validation : r.fqdn
  ])
}

resource "aws_acm_certificate" "cloudfront" {
  provider = aws.us_east_1
  count    = var.cloudfront_ec2 ? 1 : 0

  domain_name               = local.primary_domain
  subject_alternative_names = local.san_domains
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.prefix}-cloudfront-cert"
  }
}

resource "aws_route53_record" "cloudfront_cert_validation" {
  for_each = var.cloudfront_ec2 ? toset(local.full_domains) : toset([])
  zone_id  = data.aws_route53_zone.this.zone_id

  name = one([
    for dvo in aws_acm_certificate.cloudfront[0].domain_validation_options :
    dvo.resource_record_name if dvo.domain_name == each.value
  ])
  type = one([
    for dvo in aws_acm_certificate.cloudfront[0].domain_validation_options :
    dvo.resource_record_type if dvo.domain_name == each.value
  ])
  records = [one([
    for dvo in aws_acm_certificate.cloudfront[0].domain_validation_options :
    dvo.resource_record_value if dvo.domain_name == each.value
  ])]

  ttl             = 300
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "cloudfront" {
  provider = aws.us_east_1
  count    = var.cloudfront_ec2 ? 1 : 0

  certificate_arn = aws_acm_certificate.cloudfront[0].arn
  validation_record_fqdns = distinct([
    for r in aws_route53_record.cloudfront_cert_validation : r.fqdn
  ])
}
