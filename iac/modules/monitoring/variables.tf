variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "kms_key_arn" {
  description = "Llave KMS de la plataforma."
  type        = string
}

variable "alarm_email" {
  description = "Correo que recibe los avisos de las alarmas. Vacío: sin suscripción por correo."
  type        = string
  default     = ""
}

variable "alb_arn_suffix" {
  description = "Sufijo del ARN del ALB."
  type        = string
}

variable "target_group_arn_suffixes" {
  description = "Sufijo del ARN del target group de cada servicio."
  type        = map(string)
}

variable "ecs_cluster_name" {
  description = "Clúster de ECS."
  type        = string
}

variable "ecs_service_names" {
  description = "Servicios de ECS."
  type        = map(string)
}

variable "ecs_autoscaling_resource_ids" {
  description = "ID de escalado de cada servicio de ECS."
  type        = map(string)
}

variable "ecs_task_role_name" {
  description = "Rol de las tareas: escribe la auditoría y no puede borrarla."
  type        = string
}

variable "dlq_names" {
  description = "Colas de mensajes fallidos."
  type        = map(string)
}

variable "db_instance_id" {
  description = "Identificador de la instancia de RDS."
  type        = string
}

variable "error_rate_percent" {
  description = "Porcentaje de solicitudes fallidas en 5 minutos que activa la alarma (RNF-25)."
  type        = number
  default     = 1
}

variable "latency_seconds" {
  description = "Tiempo de respuesta (percentil 95) que activa la alarma (RNF-25)."
  type        = number
  default     = 2
}

variable "audit_retention_days" {
  description = "Días de conservación de los registros de auditoría (RNF-17)."
  type        = number
  default     = 365
}
