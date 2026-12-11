output "topic_arn" {
  description = "ARN del tema de eventos."
  value       = aws_sns_topic.eventos.arn
}

output "queue_arns" {
  description = "ARN de las colas de notificaciones y verificación."
  value       = { for name, q in aws_sqs_queue.main : name => q.arn }
}

output "queue_names" {
  description = "Nombre de las colas de notificaciones y verificación."
  value       = { for name, q in aws_sqs_queue.main : name => q.name }
}

output "dlq_names" {
  description = "Nombre de cada cola de mensajes fallidos."
  value       = { for name, q in aws_sqs_queue.dlq : name => q.name }
}

output "cobros_queue_name" {
  description = "Nombre de la cola de cobros pendientes."
  value       = aws_sqs_queue.cobros.name
}

output "verificar_function_name" {
  description = "Nombre de la Lambda Verificar."
  value       = aws_lambda_function.verificar.function_name
}