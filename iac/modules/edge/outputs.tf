output "web_url" {
  description = "Dirección de la web: el dominio propio si existe, si no el de CloudFront."
  value       = "https://${local.con_dominio ? var.domain_name : aws_cloudfront_distribution.main.domain_name}"
}

output "cloudfront_domain_name" {
  description = "Dominio de CloudFront (...cloudfront.net)."
  value       = aws_cloudfront_distribution.main.domain_name
}

output "cloudfront_distribution_id" {
  description = "ID de la distribución, usado para invalidar la caché."
  value       = aws_cloudfront_distribution.main.id
}

output "web_bucket_name" {
  description = "Bucket con los archivos de la web."
  value       = aws_s3_bucket.web.bucket
}

output "hosted_zone_id" {
  description = "Zona alojada de Route 53 (solo con dominio propio)."
  value       = local.con_dominio ? data.aws_route53_zone.main[0].zone_id : null
}
