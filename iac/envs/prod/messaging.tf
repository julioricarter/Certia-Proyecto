# ---------------------------------------------------------------------------
# Desacople: SNS, colas SQS con DLQ, Lambda Verificar y EventBridge Scheduler
# ---------------------------------------------------------------------------

module "messaging" {
  source = "../../modules/messaging"

  name_prefix               = local.name_prefix
  kms_key_arn               = module.kms.key_arn
  ecs_task_role_name        = module.ecs.task_role_name
  verificaciones_table_name = module.data.verificaciones_table_name
  verificaciones_table_arn  = module.data.verificaciones_table_arn
  antecedentes_secret_arn   = module.security.external_secret_arns["antecedentes"]
  verificar_source_dir      = "${path.root}/../../../lambdas/verificar/src"
}

output "sns_topic_arn" {
  description = "ARN del tema de eventos."
  value       = module.messaging.topic_arn
}