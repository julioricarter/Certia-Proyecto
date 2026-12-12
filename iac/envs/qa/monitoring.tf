# ---------------------------------------------------------------------------
# Operación: alarmas con acción automática, auditoría de 1 año y panel
# ---------------------------------------------------------------------------
variable "alarm_email" {
  description = "Correo que recibe los avisos de las alarmas. Vacío: sin aviso por correo."
  type        = string
  default     = ""
}

module "monitoring" {
  source = "../../modules/monitoring"

  name_prefix                  = local.name_prefix
  kms_key_arn                  = module.kms.key_arn
  alarm_email                  = var.alarm_email
  alb_arn_suffix               = module.alb.alb_arn_suffix
  target_group_arn_suffixes    = module.alb.target_group_arn_suffixes
  ecs_cluster_name             = module.ecs.cluster_name
  ecs_service_names            = module.ecs.service_names
  ecs_autoscaling_resource_ids = module.ecs.autoscaling_resource_ids
  ecs_task_role_name           = module.ecs.task_role_name
  dlq_names                    = module.messaging.dlq_names
  db_instance_id               = module.data.db_instance_id
}

output "audit_log_group_name" {
  description = "Grupo de registros de auditoría."
  value       = module.monitoring.audit_log_group_name
}
