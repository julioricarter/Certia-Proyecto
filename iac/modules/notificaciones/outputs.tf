output "notificar_function_name" {
  description = "Nombre de la Lambda Notificar."
  value       = aws_lambda_function.notificar.function_name
}

output "sender_identity_arn" {
  description = "ARN de la identidad de SES del remitente."
  value       = aws_sesv2_email_identity.remitente.arn
}
