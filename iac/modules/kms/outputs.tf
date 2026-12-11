output "key_arn" {
  description = "ARN de la llave KMS de la plataforma."
  value       = aws_kms_key.main.arn
}

output "key_id" {
  description = "ID de la llave KMS de la plataforma."
  value       = aws_kms_key.main.key_id
}

output "alias_name" {
  description = "Alias de la llave KMS."
  value       = aws_kms_alias.main.name
}