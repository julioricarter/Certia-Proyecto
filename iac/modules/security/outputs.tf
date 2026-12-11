output "alb_security_group_id" {
  description = "ID del security group del ALB."
  value       = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  description = "ID del security group de las tareas de ECS."
  value       = aws_security_group.ecs.id
}

output "db_security_group_id" {
  description = "ID del security group de RDS."
  value       = aws_security_group.db.id
}

output "external_secret_arns" {
  description = "ARN de cada secreto de servicios externos."
  value       = { for name, secret in aws_secretsmanager_secret.external : name => secret.arn }
}