output "websocket_url" {
  description = "URL wss:// a la que se conecta la web del hogar."
  value       = "${aws_apigatewayv2_api.websocket.api_endpoint}/${aws_apigatewayv2_stage.websocket.name}"
}

output "conexiones_table_name" {
  description = "Nombre de la tabla de conexiones."
  value       = aws_dynamodb_table.conexiones.name
}

output "conexiones_function_name" {
  description = "Nombre de la Lambda de Conexiones."
  value       = aws_lambda_function.conexiones.function_name
}
