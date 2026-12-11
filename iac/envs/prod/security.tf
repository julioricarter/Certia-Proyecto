# ---------------------------------------------------------------------------
# Seguridad: security groups encadenados y secretos de servicios externos
# ---------------------------------------------------------------------------
variable "alb_listener_port" {
  description = "Puerto por el que CloudFront llega al ALB (80 sin dominio propio, 443 con certificado)."
  type        = number
  default     = 80
}

module "security" {
  source = "../../modules/security"

  name_prefix       = local.name_prefix
  vpc_id            = module.network.vpc_id
  kms_key_arn       = module.kms.key_arn
  alb_listener_port = var.alb_listener_port
}