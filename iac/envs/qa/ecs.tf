# ---------------------------------------------------------------------------
# Cómputo: ECS Fargate con los servicios de solicitudes, asignación y pagos
# ---------------------------------------------------------------------------
variable "image_tag" {
  description = "Tag de la imagen de los servicios (lo fija el pipeline con el commit)."
  type        = string
  default     = "1.0.0"
}

variable "ecs_services" {
  description = "CPU, memoria y tareas mínimas y máximas de cada servicio."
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

variable "ecs_night_min_tasks" {
  description = "Tareas mínimas de 00:00 a 06:00 (hora de Lima)."
  type        = number
  default     = 2
}

variable "app_log_retention_days" {
  description = "Días de retención de los registros de los servicios."
  type        = number
  default     = 365
}

module "ecs" {
  source = "../../modules/ecs"

  name_prefix           = local.name_prefix
  app_subnet_ids        = module.network.app_subnet_ids
  ecs_security_group_id = module.security.ecs_security_group_id
  target_group_arns     = module.alb.target_group_arns
  repository_urls       = module.ecr.repository_urls
  image_tag             = var.image_tag
  kms_key_arn           = module.kms.key_arn
  db_address            = module.data.db_address
  db_port               = module.data.db_port
  db_secret_arn         = module.data.db_master_secret_arn
  services              = var.ecs_services
  night_min_tasks       = var.ecs_night_min_tasks
  log_retention_days    = var.app_log_retention_days

  # Los target groups deben estar asociados a las reglas del ALB antes de crear los servicios.
  depends_on = [module.alb]
}

output "ecs_cluster_name" {
  description = "Nombre del clúster de ECS."
  value       = module.ecs.cluster_name
}

output "ecs_image_tag" {
  description = "Tag de la imagen desplegada; lo usa la detección de drift."
  value       = var.image_tag
}