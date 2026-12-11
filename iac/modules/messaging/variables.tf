variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS que cifra el tema, las colas y la Lambda."
  type        = string
}

variable "ecs_task_role_name" {
  description = "Rol de las tareas de ECS, que publica eventos y lee los cobros pendientes."
  type        = string
}

variable "verificaciones_table_name" {
  description = "Tabla DynamoDB donde la Lambda Verificar guarda el resultado."
  type        = string
}

variable "verificaciones_table_arn" {
  description = "ARN de la tabla de verificaciones."
  type        = string
}

variable "antecedentes_secret_arn" {
  description = "Secreto con la clave del servicio de antecedentes."
  type        = string
}

variable "antecedentes_url" {
  description = "URL del servicio de antecedentes del Estado."
  type        = string
  default     = "https://antecedentes.example.gob.pe/api/v1/consulta"
}

variable "verificar_source_dir" {
  description = "Carpeta con el código de la Lambda Verificar."
  type        = string
}

variable "message_retention_seconds" {
  description = "Tiempo que una cola conserva un evento sin procesar: 4 días (RNF-06)."
  type        = number
  default     = 345600
}

variable "log_retention_days" {
  description = "Días de retención de los registros de la Lambda."
  type        = number
  default     = 365
}