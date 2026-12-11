# ---------------------------------------------------------------------------
# Red y cómputo: Application Load Balancer
# ---------------------------------------------------------------------------
variable "alb_certificate_arn" {
  description = "Certificado de ACM en us-east-2 para el ALB. Vacío mientras no haya dominio propio."
  type        = string
  default     = ""
}

module "alb" {
  source = "../../modules/alb"

  name_prefix           = local.name_prefix
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
  listener_port         = var.alb_listener_port
  certificate_arn       = var.alb_certificate_arn
}

output "alb_dns_name" {
  description = "Nombre DNS del ALB."
  value       = module.alb.alb_dns_name
}