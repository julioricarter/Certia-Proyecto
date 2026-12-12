output "alarm_topic_arn" {
  description = "Tema SNS de las alarmas."
  value       = aws_sns_topic.alarmas.arn
}

output "audit_log_group_name" {
  description = "Grupo de registros de auditoría (1 año)."
  value       = aws_cloudwatch_log_group.auditoria.name
}

output "dashboard_name" {
  description = "Panel de CloudWatch."
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}
