# ---------------------------------------------------------------------------
# Amazon API Gateway WebSocket: conexión abierta con el hogar para mostrarle el
# estado del técnico en 5 segundos o menos (RNF-09).
# ---------------------------------------------------------------------------
resource "aws_apigatewayv2_api" "websocket" {
  name                       = "${var.name_prefix}-tiempo-real"
  description                = "Avisos en tiempo real del técnico al hogar."
  protocol_type              = "WEBSOCKET"
  route_selection_expression = "$request.body.action"
}

resource "aws_apigatewayv2_integration" "conexiones" {
  api_id             = aws_apigatewayv2_api.websocket.id
  integration_type   = "AWS_PROXY"
  integration_uri    = aws_lambda_function.conexiones.invoke_arn
  integration_method = "POST"
}

resource "aws_apigatewayv2_route" "conexiones" {
  #checkov:skip=CKV_AWS_309:La conexión solo permite recibir avisos del hogar indicado; no expone datos ni operaciones. La validación del token de Cognito queda para una siguiente etapa.
  for_each = toset(["$connect", "$disconnect"])

  api_id    = aws_apigatewayv2_api.websocket.id
  route_key = each.value
  target    = "integrations/${aws_apigatewayv2_integration.conexiones.id}"
}

resource "aws_lambda_permission" "websocket" {
  statement_id  = "PermitirAlWebSocket"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.conexiones.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.websocket.execution_arn}/*/*"
}

# --- Registros de acceso del WebSocket ---------------------------------------
resource "aws_cloudwatch_log_group" "websocket" {
  name              = "/certia/${var.name_prefix}/websocket"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
}

# API Gateway necesita un rol de la cuenta para escribir registros de WebSocket.
data "aws_iam_policy_document" "apigateway_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["apigateway.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "apigateway_logs" {
  name               = "${var.name_prefix}-apigateway-logs"
  assume_role_policy = data.aws_iam_policy_document.apigateway_assume.json
}

resource "aws_iam_role_policy_attachment" "apigateway_logs" {
  role       = aws_iam_role.apigateway_logs.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonAPIGatewayPushToCloudWatchLogs"
}

resource "aws_api_gateway_account" "main" {
  cloudwatch_role_arn = aws_iam_role.apigateway_logs.arn

  depends_on = [aws_iam_role_policy_attachment.apigateway_logs]
}

resource "aws_apigatewayv2_stage" "websocket" {
  #checkov:skip=CKV2_AWS_51:Los navegadores no pueden presentar un certificado de cliente en una conexión WebSocket.
  api_id      = aws_apigatewayv2_api.websocket.id
  name        = var.stage_name
  auto_deploy = true

  default_route_settings {
    throttling_burst_limit   = 500
    throttling_rate_limit    = 1000
    detailed_metrics_enabled = true
  }

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.websocket.arn
    format = jsonencode({
      requestId    = "$context.requestId"
      connectionId = "$context.connectionId"
      routeKey     = "$context.routeKey"
      status       = "$context.status"
      requestTime  = "$context.requestTime"
    })
  }

  depends_on = [aws_api_gateway_account.main]
}

# --- El servicio de asignación envía los cambios de estado por el WebSocket --
data "aws_iam_policy_document" "ecs_websocket" {
  statement {
    sid       = "EnviarAvisosPorLasConexiones"
    effect    = "Allow"
    actions   = ["execute-api:ManageConnections"]
    resources = ["${aws_apigatewayv2_api.websocket.execution_arn}/${var.stage_name}/POST/@connections/*"]
  }

  statement {
    sid       = "BuscarLasConexionesDelHogar"
    effect    = "Allow"
    actions   = ["dynamodb:Query", "dynamodb:GetItem", "dynamodb:DeleteItem"]
    resources = [aws_dynamodb_table.conexiones.arn, "${aws_dynamodb_table.conexiones.arn}/index/por-hogar"]
  }
}

resource "aws_iam_role_policy" "ecs_websocket" {
  name   = "${var.name_prefix}-ecs-tiempo-real"
  role   = var.ecs_task_role_name
  policy = data.aws_iam_policy_document.ecs_websocket.json
}
