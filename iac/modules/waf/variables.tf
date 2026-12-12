variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "rate_limit_per_minute" {
  description = "Solicitudes por minuto que puede enviar una misma IP antes de ser bloqueada (RNF-13)."
  type        = number
  default     = 6000
}

variable "log_retention_days" {
  description = "Días de retención de los registros del WAF."
  type        = number
  default     = 365
}