variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS de la plataforma."
  type        = string
}

variable "ecs_task_role_name" {
  description = "Rol de las tareas de ECS: el servicio de asignación envía los avisos por el WebSocket."
  type        = string
}

variable "conexiones_source_dir" {
  description = "Carpeta con el código de la Lambda de Conexiones."
  type        = string
}

variable "stage_name" {
  description = "Nombre de la etapa del WebSocket."
  type        = string
  default     = "v1"
}

variable "log_retention_days" {
  description = "Días de retención de los registros."
  type        = number
  default     = 365
}
