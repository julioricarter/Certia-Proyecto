# ---------------------------------------------------------------------------
# Desacople: Lambda Notificar con SMS (SNS) y correo (SES)
# ---------------------------------------------------------------------------
variable "sender_email" {
  description = "Correo remitente de los comprobantes (se verifica con un enlace que envía AWS)."
  type        = string
  default     = "no-responder@example.com"
}

module "notificaciones" {
  source = "../../modules/notificaciones"

  name_prefix              = local.name_prefix
  kms_key_arn              = module.kms.key_arn
  notificaciones_queue_arn = module.messaging.queue_arns["notificaciones"]
  sender_email             = var.sender_email
  notificar_source_dir     = "${path.root}/../../../lambdas/notificar/src"
}
