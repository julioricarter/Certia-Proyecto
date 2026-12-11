locals {
  verificar_name = "${var.name_prefix}-verificar"
}

data "archive_file" "verificar" {
  type        = "zip"
  source_dir  = var.verificar_source_dir
  output_path = "${path.root}/.build/verificar.zip"
}

resource "aws_cloudwatch_log_group" "verificar" {
  name              = "/aws/lambda/${local.verificar_name}"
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

resource "aws_iam_role" "verificar" {
  name               = local.verificar_name
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy_attachment" "verificar_xray" {
  role       = aws_iam_role.verificar.name
  policy_arn = "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess"
}

data "aws_iam_policy_document" "verificar" {
  statement {
    sid       = "EscribirSusRegistros"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.verificar.arn}:*"]
  }

  statement {
    sid       = "LeerLaColaDeVerificacion"
    effect    = "Allow"
    actions   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
    resources = [aws_sqs_queue.main["verificacion"].arn]
  }

  statement {
    sid       = "GuardarElResultado"
    effect    = "Allow"
    actions   = ["dynamodb:PutItem"]
    resources = [var.verificaciones_table_arn]
  }

  statement {
    sid       = "LeerLaClaveDelServicioDeAntecedentes"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [var.antecedentes_secret_arn]
  }

  statement {
    sid       = "UsarLaLlaveDeLaPlataforma"
    effect    = "Allow"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey"]
    resources = [var.kms_key_arn]
  }
}

resource "aws_iam_role_policy" "verificar" {
  name   = local.verificar_name
  role   = aws_iam_role.verificar.id
  policy = data.aws_iam_policy_document.verificar.json
}

resource "aws_lambda_function" "verificar" {
  
  #checkov:skip=CKV_AWS_116:Los fallos vuelven a la cola de verificación, que ya tiene su propia DLQ.
  
  #checkov:skip=CKV_AWS_115:Las cuentas nuevas tienen un límite de concurrencia bajo; reservar concurrencia haría fallar el despliegue.
  
  #checkov:skip=CKV_AWS_117:Llama al servicio de antecedentes por internet; fuera de la VPC no necesita NAT.
  
  #checkov:skip=CKV_AWS_272:El código se empaqueta en el pipeline desde el repositorio revisado por PR; no se usa firma de código.
  
  function_name    = local.verificar_name
  description      = "Verifica los antecedentes penales y policiales de los técnicos."
  role             = aws_iam_role.verificar.arn
  runtime          = "nodejs22.x"
  handler          = "index.handler"
  filename         = data.archive_file.verificar.output_path
  source_code_hash = data.archive_file.verificar.output_base64sha256
  timeout          = 30
  memory_size      = 256
  kms_key_arn      = var.kms_key_arn

  environment {
    variables = {
      TABLA_VERIFICACIONES = var.verificaciones_table_name
      URL_ANTECEDENTES     = var.antecedentes_url
      SECRETO_ANTECEDENTES = var.antecedentes_secret_arn
    }
  }

  tracing_config {
    mode = "Active"
  }

  depends_on = [aws_cloudwatch_log_group.verificar]
}

resource "aws_lambda_event_source_mapping" "verificar" {
  event_source_arn        = aws_sqs_queue.main["verificacion"].arn
  function_name           = aws_lambda_function.verificar.arn
  batch_size              = 5
  function_response_types = ["ReportBatchItemFailures"]
}