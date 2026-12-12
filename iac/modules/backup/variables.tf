variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "kms_key_arn" {
  description = "Llave KMS de la plataforma (us-east-2) para la bóveda principal."
  type        = string
}

variable "resource_arns" {
  description = "Recursos que se respaldan cada día: RDS y la tabla de verificaciones."
  type        = list(string)
}

variable "db_instance_arn" {
  description = "Instancia de RDS que se restaura cada mes como prueba."
  type        = string
}

variable "retention_days" {
  description = "Días que se conserva cada respaldo (RNF-21)."
  type        = number
  default     = 35
}

variable "backup_schedule" {
  description = "Hora del respaldo diario (UTC): 08:00 UTC son las 03:00 en Lima."
  type        = string
  default     = "cron(0 8 * * ? *)"
}

variable "restore_test_schedule" {
  description = "Prueba de restauración mensual (UTC): día 1 a las 09:00 UTC."
  type        = string
  default     = "cron(0 9 1 * ? *)"
}
