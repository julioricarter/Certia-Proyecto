# ---------------------------------------------------------------------------
# Borde: S3 de la web, CloudFront, Route 53 y ACM (estos dos solo con dominio)
# ---------------------------------------------------------------------------
variable "domain_name" {
  description = "Dominio propio registrado en Route 53. Vacío: se usa *.cloudfront.net (prod lo define en prod.tfvars)."
  type        = string
  default     = ""
}

module "edge" {
  source = "../../modules/edge"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name_prefix     = local.name_prefix
  alb_dns_name    = module.alb.alb_dns_name
  waf_web_acl_arn = module.waf.web_acl_arn
  web_source_dir  = "${path.root}/../../../web"
  domain_name     = var.domain_name
}

output "web_url" {
  description = "Dirección de la web."
  value       = module.edge.web_url
}
