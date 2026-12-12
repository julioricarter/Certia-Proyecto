# ---------------------------------------------------------------------------
# AWS Lambda de Conexiones: registra la conexión al abrirse y la borra al cerrarse.
# ---------------------------------------------------------------------------
locals {
  conexiones_name = "${var.name_prefix}-conexiones"
}

data "archive_file" "conexiones" {
  type        = "zip"
  source_dir  = var.conexiones_source_dir
  output_path = "${path.root}/.build/conexiones.zip"
}

resource "aws_cloudwatch_log_group" "conexiones" {
  name              = "/aws/lambda/${local.conexiones_name}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "conexiones" {
  name               = local.conexiones_name
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy_attachment" "conexiones_xray" {
  role       = aws_iam_role.conexiones.name
  policy_arn = "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess"
}

data "aws_iam_policy_document" "conexiones" {
  statement {
    sid       = "EscribirSusRegistros"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.conexiones.arn}:*"]
  }

  statement {
    sid       = "RegistrarYBorrarConexiones"
    effect    = "Allow"
    actions   = ["dynamodb:PutItem", "dynamodb:DeleteItem"]
    resources = [aws_dynamodb_table.conexiones.arn]
  }

  statement {
    sid       = "UsarLaLlaveDeLaPlataforma"
    effect    = "Allow"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey"]
    resources = [var.kms_key_arn]
  }
}

resource "aws_iam_role_policy" "conexiones" {
  name   = local.conexiones_name
  role   = aws_iam_role.conexiones.id
  policy = data.aws_iam_policy_document.conexiones.json
}

resource "aws_lambda_function" "conexiones" {
  #checkov:skip=CKV_AWS_116:API Gateway la invoca de forma síncrona; si falla, el navegador del hogar vuelve a conectarse.
  #checkov:skip=CKV_AWS_115:Las cuentas nuevas tienen un límite de concurrencia bajo; reservar concurrencia haría fallar el despliegue.
  #checkov:skip=CKV_AWS_117:Solo usa DynamoDB, un servicio público de AWS; fuera de la VPC no necesita NAT.
  #checkov:skip=CKV_AWS_272:El código se empaqueta en el pipeline desde el repositorio revisado por PR; no se usa firma de código.
  function_name    = local.conexiones_name
  description      = "Registra y elimina las conexiones WebSocket de los hogares."
  role             = aws_iam_role.conexiones.arn
  runtime          = "nodejs22.x"
  handler          = "index.handler"
  filename         = data.archive_file.conexiones.output_path
  source_code_hash = data.archive_file.conexiones.output_base64sha256
  timeout          = 10
  memory_size      = 128
  kms_key_arn      = var.kms_key_arn

  environment {
    variables = {
      TABLA_CONEXIONES = aws_dynamodb_table.conexiones.name
    }
  }

  tracing_config {
    mode = "Active"
  }

  depends_on = [aws_cloudwatch_log_group.conexiones]
}
