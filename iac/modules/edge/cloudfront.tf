# ---------------------------------------------------------------------------
# Amazon CloudFront: entrada única por HTTPS desde la ubicación de borde de Lima,
# con dos orígenes: S3 para la web y el ALB para la API (RNF-12).
# ---------------------------------------------------------------------------
locals {
  con_dominio = var.domain_name != ""
}

data "aws_cloudfront_cache_policy" "optimizada" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_cache_policy" "sin_cache" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_origin_request_policy" "api" {
  name = "Managed-AllViewerExceptHostHeader"
}

data "aws_cloudfront_response_headers_policy" "seguridad" {
  name = "Managed-SecurityHeadersPolicy"
}

resource "aws_cloudfront_origin_access_control" "web" {
  name                              = "${var.name_prefix}-web"
  description                       = "Acceso de CloudFront al bucket de la web"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "main" {
  #checkov:skip=CKV_AWS_86:Los accesos ya quedan en los registros del WAF; no se justifica otro bucket de logs.
  #checkov:skip=CKV_AWS_310:Cada ruta tiene un solo origen; si el origen falla, la web se sigue entregando desde la caché.
  #checkov:skip=CKV_AWS_174:Sin dominio propio CloudFront usa su certificado por defecto; con dominio se exige TLS 1.2 (TLSv1.2_2021).
  #checkov:skip=CKV2_AWS_42:Sin dominio propio se usa el certificado por defecto de CloudFront; con dominio se usa el de ACM.
  #checkov:skip=CKV2_AWS_47:La Web ACL del módulo waf incluye AWSManagedRulesKnownBadInputsRuleSet (Log4j); Checkov no sigue la referencia entre módulos.
  enabled             = true
  is_ipv6_enabled     = true
  http_version        = "http2and3"
  comment             = "Certia ${var.name_prefix}"
  default_root_object = "index.html"
  price_class         = "PriceClass_All"
  web_acl_id          = var.waf_web_acl_arn
  aliases             = local.con_dominio ? [var.domain_name] : []

  origin {
    origin_id                = "web"
    domain_name              = aws_s3_bucket.web.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.web.id
  }

  origin {
    origin_id   = "api"
    domain_name = var.alb_dns_name

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = var.alb_origin_protocol
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  # La web: se guarda en caché y siempre por HTTPS.
  default_cache_behavior {
    target_origin_id           = "web"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD", "OPTIONS"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.optimizada.id
    response_headers_policy_id = data.aws_cloudfront_response_headers_policy.seguridad.id
  }

  # La API: nunca se guarda en caché y pasa el token del usuario al ALB.
  ordered_cache_behavior {
    path_pattern               = "/api/*"
    target_origin_id           = "api"
    viewer_protocol_policy     = "https-only"
    allowed_methods            = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.sin_cache.id
    origin_request_policy_id   = data.aws_cloudfront_origin_request_policy.api.id
    response_headers_policy_id = data.aws_cloudfront_response_headers_policy.seguridad.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations        = var.allowed_countries
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = !local.con_dominio
    acm_certificate_arn            = local.con_dominio ? aws_acm_certificate_validation.web[0].certificate_arn : null
    ssl_support_method             = local.con_dominio ? "sni-only" : null
    minimum_protocol_version       = local.con_dominio ? "TLSv1.2_2021" : "TLSv1"
  }
}
