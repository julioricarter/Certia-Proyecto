locals {
  # Notificaciones: 3 intentos. Verificación: cada 15 minutos durante 24 horas.
  colas_con_dlq = {
    notificaciones = { visibilidad = 60, intentos = 3 }
    verificacion   = { visibilidad = 900, intentos = 96 }
  }
}

resource "aws_sqs_queue" "dlq" {
  for_each = local.colas_con_dlq

  name                      = "${var.name_prefix}-${each.key}-dlq"
  message_retention_seconds = 1209600
  kms_master_key_id         = var.kms_key_arn
}

resource "aws_sqs_queue" "main" {
  for_each = local.colas_con_dlq

  name                       = "${var.name_prefix}-${each.key}"
  visibility_timeout_seconds = each.value.visibilidad
  message_retention_seconds  = var.message_retention_seconds
  kms_master_key_id          = var.kms_key_arn

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[each.key].arn
    maxReceiveCount     = each.value.intentos
  })
}

# Permite que cada DLQ devuelva sus mensajes a su cola de origen.
resource "aws_sqs_queue_redrive_allow_policy" "dlq" {
  for_each = local.colas_con_dlq

  queue_url = aws_sqs_queue.dlq[each.key].id
  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.main[each.key].arn]
  })
}

resource "aws_sqs_queue" "cobros" {
  name                       = "${var.name_prefix}-cobros-pendientes"
  visibility_timeout_seconds = 300
  message_retention_seconds  = var.message_retention_seconds
  kms_master_key_id          = var.kms_key_arn
}

# --- Suscripciones: Cada cola recibe solo los eventos que le interesan -------
data "aws_iam_policy_document" "sns_to_queue" {
  for_each = local.colas_con_dlq

  statement {
    sid       = "RecibirEventosDelTema"
    effect    = "Allow"
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.main[each.key].arn]

    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sns_topic.eventos.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "sns_to_queue" {
  for_each = local.colas_con_dlq

  queue_url = aws_sqs_queue.main[each.key].id
  policy    = data.aws_iam_policy_document.sns_to_queue[each.key].json
}

locals {
  filtros = {
    notificaciones = ["oferta_trabajo", "tecnico_en_camino", "tecnico_llego", "comprobante_pago", "resumen_servicio"]
    verificacion   = ["tecnico_registrado", "reverificar_tecnico"]
  }
}

resource "aws_sns_topic_subscription" "queue" {
  for_each = local.colas_con_dlq

  topic_arn            = aws_sns_topic.eventos.arn
  protocol             = "sqs"
  endpoint             = aws_sqs_queue.main[each.key].arn
  raw_message_delivery = true
  filter_policy_scope  = "MessageBody"
  filter_policy        = jsonencode({ tipo = local.filtros[each.key] })

  depends_on = [aws_sqs_queue_policy.sns_to_queue]
}