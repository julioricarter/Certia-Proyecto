# ---------------------------------------------------------------------------
# Tiempo real: API Gateway WebSocket, Lambda de Conexiones y DynamoDB
# ---------------------------------------------------------------------------
module "realtime" {
  source = "../../modules/realtime"

  name_prefix           = local.name_prefix
  kms_key_arn           = module.kms.key_arn
  ecs_task_role_name    = module.ecs.task_role_name
  conexiones_source_dir = "${path.root}/../../../lambdas/conexiones/src"
}

output "websocket_url" {
  description = "URL del WebSocket de los hogares."
  value       = module.realtime.websocket_url
}
