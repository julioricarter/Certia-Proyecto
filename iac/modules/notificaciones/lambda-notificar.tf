# ---------------------------------------------------------------------------
# AWS Lambda Notificar: avisos urgentes por SMS (SNS) y comprobantes por
# correo (SES), leídos de la cola de notificaciones (RNF-11).
# ---------------------------------------------------------------------------
locals {
  notificar_name = "${var.name_prefix}-notificar"
}

data "archive_file" "notificar" {
  type        = "zip"
  source_dir  = var.notificar_source_dir
  output_path = "${path.root}/.build/notificar.zip"
}

resource "aws_cloudwatch_log_group" "notificar" {
  name              = "/aws/lambda/${local.notificar_name}"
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

resource "aws_iam_role" "notificar" {
  name               = local.notificar_name
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy_attachment" "notificar_xray" {
  role       = aws_iam_role.notificar.name
  policy_arn = "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess"
}

data "aws_iam_policy_document" "notificar" {
  #checkov:skip=CKV_AWS_290:Un SMS se envía a un número de teléfono, que no tiene ARN; sns:Publish queda negado en todos los temas.
  #checkov:skip=CKV_AWS_355:Un SMS se envía a un número de teléfono, que no tiene ARN; sns:Publish queda negado en todos los temas.
  #checkov:skip=CKV_AWS_111:sns:Publish con "*" es necesario para enviar SMS; la sentencia NoPublicarEnTemas lo niega en cualquier tema.
  statement {
    sid       = "EscribirSusRegistros"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.notificar.arn}:*"]
  }

  statement {
    sid       = "LeerLaColaDeNotificaciones"
    effect    = "Allow"
    actions   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
    resources = [var.notificaciones_queue_arn]
  }

  statement {
    sid       = "EnviarSmsSoloANumerosDeTelefono"
    effect    = "Allow"
    actions   = ["sns:Publish"]
    resources = ["*"]
  }

  # sns:Protocol solo se evalúa en Subscribe, no en Publish: el límite a números
  # de teléfono se logra negando la publicación en cualquier tema.
  statement {
    sid       = "NoPublicarEnTemas"
    effect    = "Deny"
    actions   = ["sns:Publish"]
    resources = ["arn:aws:sns:*:*:*"]
  }

  statement {
    sid       = "EnviarCorreosDesdeElRemitente"
    effect    = "Allow"
    actions   = ["ses:SendEmail"]
    resources = [aws_sesv2_email_identity.remitente.arn]
  }

  statement {
    sid       = "UsarLaLlaveDeLaPlataforma"
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = [var.kms_key_arn]
  }
}

resource "aws_iam_role_policy" "notificar" {
  name   = local.notificar_name
  role   = aws_iam_role.notificar.id
  policy = data.aws_iam_policy_document.notificar.json
}

resource "aws_lambda_function" "notificar" {
  #checkov:skip=CKV_AWS_116:Los fallos vuelven a la cola de notificaciones, que ya tiene su propia DLQ.
  #checkov:skip=CKV_AWS_115:Las cuentas nuevas tienen un límite de concurrencia bajo; reservar concurrencia haría fallar el despliegue.
  #checkov:skip=CKV_AWS_117:Solo llama a SNS y SES, servicios públicos de AWS; fuera de la VPC no necesita NAT.
  #checkov:skip=CKV_AWS_272:El código se empaqueta en el pipeline desde el repositorio revisado por PR; no se usa firma de código.
  function_name    = local.notificar_name
  description      = "Envía los avisos urgentes por SMS y los comprobantes por correo."
  role             = aws_iam_role.notificar.arn
  runtime          = "nodejs22.x"
  handler          = "index.handler"
  filename         = data.archive_file.notificar.output_path
  source_code_hash = data.archive_file.notificar.output_base64sha256
  timeout          = 30
  memory_size      = 256
  kms_key_arn      = var.kms_key_arn

  environment {
    variables = {
      REMITENTE_CORREO = var.sender_email
    }
  }

  tracing_config {
    mode = "Active"
  }

  depends_on = [aws_cloudwatch_log_group.notificar]
}

resource "aws_lambda_event_source_mapping" "notificar" {
  event_source_arn        = var.notificaciones_queue_arn
  function_name           = aws_lambda_function.notificar.arn
  batch_size              = 10
  function_response_types = ["ReportBatchItemFailures"]
}
