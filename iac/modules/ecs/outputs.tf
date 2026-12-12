output "cluster_name" {
  description = "Nombre del clúster de ECS."
  value       = aws_ecs_cluster.main.name
}

output "service_names" {
  description = "Nombre de cada servicio de ECS."
  value       = { for name, svc in aws_ecs_service.service : name => svc.name }
}

output "task_role_name" {
  description = "Rol de las tareas: messaging y realtime le agregan permisos."
  value       = aws_iam_role.task.name
}

output "task_role_arn" {
  description = "ARN del rol de las tareas."
  value       = aws_iam_role.task.arn
}

output "autoscaling_resource_ids" {
  description = "ID de escalado de cada servicio, usado por las alarmas de latencia."
  value       = { for name, target in aws_appautoscaling_target.service : name => target.resource_id }
}