output "db_instance_id" {
  description = "Identificador de la instancia de RDS."
  value       = aws_db_instance.main.identifier
}

output "db_instance_arn" {
  description = "ARN de la instancia de RDS."
  value       = aws_db_instance.main.arn
}

output "db_address" {
  description = "Dirección DNS de la instancia primaria (no cambia tras un failover)."
  value       = aws_db_instance.main.address
}

output "db_port" {
  description = "Puerto de PostgreSQL."
  value       = aws_db_instance.main.port
}

output "db_master_secret_arn" {
  description = "ARN del secreto con la contraseña de RDS, gestionado por RDS."
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}

output "verificaciones_table_name" {
  description = "Nombre de la tabla de verificaciones."
  value       = aws_dynamodb_table.verificaciones.name
}

output "verificaciones_table_arn" {
  description = "ARN de la tabla de verificaciones."
  value       = aws_dynamodb_table.verificaciones.arn
}