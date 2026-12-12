# ---------------------------------------------------------------------------
# Route 53 y AWS Certificate Manager: solo se usan si hay dominio propio
# (domain_name no vacío). La zona alojada NO se crea aquí: la creó Route 53 al
# registrar el dominio y es permanente, así que el destroy no la borra.
# El certificado de CloudFront va en us-east-1.
# ---------------------------------------------------------------------------
data "aws_route53_zone" "main" {
  count = local.con_dominio ? 1 : 0

  name         = var.domain_name
  private_zone = false
}

resource "aws_acm_certificate" "web" {
  count    = local.con_dominio ? 1 : 0
  provider = aws.us_east_1

  domain_name       = var.domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "validacion" {
  for_each = local.con_dominio ? {
    for dvo in aws_acm_certificate.web[0].domain_validation_options : dvo.domain_name => dvo
  } : {}

  zone_id         = data.aws_route53_zone.main[0].zone_id
  name            = each.value.resource_record_name
  type            = each.value.resource_record_type
  records         = [each.value.resource_record_value]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "web" {
  count    = local.con_dominio ? 1 : 0
  provider = aws.us_east_1

  certificate_arn         = aws_acm_certificate.web[0].arn
  validation_record_fqdns = [for r in aws_route53_record.validacion : r.fqdn]
}

resource "aws_route53_record" "web" {
  for_each = local.con_dominio ? toset(["A", "AAAA"]) : toset([])

  zone_id = data.aws_route53_zone.main[0].zone_id
  name    = var.domain_name
  type    = each.value

  alias {
    name                   = aws_cloudfront_distribution.main.domain_name
    zone_id                = aws_cloudfront_distribution.main.hosted_zone_id
    evaluate_target_health = false
  }
}
