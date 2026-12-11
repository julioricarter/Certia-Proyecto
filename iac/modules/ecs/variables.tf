variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "app_subnet_ids" {
  description = "Subredes privadas de aplicación donde corren las tareas."
  type        = list(string)
}

variable "ecs_security_group_id" {
  description = "Security group de las tareas de ECS."
  type        = string
}

variable "target_group_arns" {
  description = "Target group del ALB de cada servicio."
  type        = map(string)
}

variable "repository_urls" {
  description = "Repositorio de ECR de cada servicio."
  type        = map(string)
}

variable "image_tag" {
  description = "Tag de la imagen que se despliega (lo fija el pipeline con el commit)."
  type        = string
  default     = "1.0.0"
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS de la plataforma."
  type        = string
}

variable "db_address" {
  description = "Dirección de la base de datos."
  type        = string
}

variable "db_port" {
  description = "Puerto de la base de datos."
  type        = number
}

variable "db_secret_arn" {
  description = "Secreto con las credenciales de RDS."
  type        = string
}

variable "app_port" {
  description = "Puerto en el que escuchan los contenedores."
  type        = number
  default     = 8080
}

variable "services" {
  description = "Tamaño y escalado de cada servicio (Tabla 2 del informe)."
  type = map(object({
    cpu       = number
    memory    = number
    min_tasks = number
    max_tasks = number
  }))
  default = {
    solicitudes = { cpu = 512, memory = 1024, min_tasks = 2, max_tasks = 20 }
    asignacion  = { cpu = 512, memory = 1024, min_tasks = 2, max_tasks = 10 }
    pagos       = { cpu = 256, memory = 512, min_tasks = 2, max_tasks = 6 }
  }
}

variable "cpu_target_percent" {
  description = "Uso de CPU a partir del cual se agregan tareas (RNF-08)."
  type        = number
  default     = 60
}

variable "night_min_tasks" {
  description = "Tareas mínimas de 00:00 a 06:00: una por zona (RNF-10)."
  type        = number
  default     = 2
}

variable "log_retention_days" {
  description = "Días de retención de los registros de los servicios."
  type        = number
  default     = 365
}