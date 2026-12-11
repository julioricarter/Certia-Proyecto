# ---------------------------------------------------------------------------
# Cómputo: ECS Fargate con los servicios de solicitudes, asignación y pagos
# ---------------------------------------------------------------------------
variable "image_tag" {
  description = "Tag de la imagen de los servicios (lo fija el pipeline)."
  type        = string
  default     = "1.0.0"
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

  # Los target groups deben estar asociados a las reglas del ALB antes de crear los servicios.
  depends_on = [module.alb]
}

output "ecs_cluster_name" {
  description = "Nombre del clúster de ECS."
  value       = module.ecs.cluster_name
}