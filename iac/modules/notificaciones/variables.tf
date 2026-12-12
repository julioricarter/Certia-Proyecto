variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS de la plataforma."
  type        = string
}

variable "notificaciones_queue_arn" {
  description = "Cola de notificaciones del módulo messaging."
  type        = string
}

variable "sender_email" {
  description = "Correo remitente de los comprobantes; AWS envía un enlace para verificarlo."
  type        = string
}

variable "notificar_source_dir" {
  description = "Carpeta con el código de la Lambda Notificar."
  type        = string
}

variable "log_retention_days" {
  description = "Días de retención de los registros de la Lambda."
  type        = number
  default     = 365
}
