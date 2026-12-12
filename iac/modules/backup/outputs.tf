output "backup_plan_id" {
  description = "ID del plan de respaldo diario."
  value       = aws_backup_plan.diario.id
}

output "primary_vault_name" {
  description = "Bóveda principal en us-east-2."
  value       = aws_backup_vault.principal.name
}

output "copy_vault_arn" {
  description = "Bóveda de copia en us-east-1."
  value       = aws_backup_vault.copia.arn
}
