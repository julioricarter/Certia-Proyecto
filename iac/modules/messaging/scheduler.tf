data "aws_iam_policy_document" "scheduler_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["scheduler.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "scheduler" {
  name               = "${var.name_prefix}-scheduler"
  assume_role_policy = data.aws_iam_policy_document.scheduler_assume.json
}

data "aws_iam_policy_document" "scheduler" {
  statement {
    sid       = "PublicarEventos"
    effect    = "Allow"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.eventos.arn]
  }

  statement {
    sid       = "AvisarCobrosPendientes"
    effect    = "Allow"
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.cobros.arn]
  }

  statement {
    sid    = "ReprocesarLasDLQ"
    effect = "Allow"
    actions = [
      "sqs:StartMessageMoveTask",
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:SendMessage",
    ]
    resources = concat(
      [for q in aws_sqs_queue.dlq : q.arn],
      [for q in aws_sqs_queue.main : q.arn],
    )
  }

  statement {
    sid       = "UsarLaLlaveDeLaPlataforma"
    effect    = "Allow"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey"]
    resources = [var.kms_key_arn]
  }
}

resource "aws_iam_role_policy" "scheduler" {
  name   = "${var.name_prefix}-scheduler"
  role   = aws_iam_role.scheduler.id
  policy = data.aws_iam_policy_document.scheduler.json
}

resource "aws_scheduler_schedule" "reverificacion" {
  
  #checkov:skip=CKV_AWS_297:El mensaje del schedule es una instrucción fija sin datos personales; usa el cifrado administrado por AWS.
  
  name                         = "${var.name_prefix}-reverificacion-diaria"
  description                  = "Pide revisar a los técnicos que cumplen 30 días desde su última verificación."
  schedule_expression          = "cron(0 2 * * ? *)"
  schedule_expression_timezone = "America/Lima"

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_sns_topic.eventos.arn
    role_arn = aws_iam_role.scheduler.arn
    input    = jsonencode({ tipo = "revisar_verificaciones_vencidas", dias = 30 })
  }
}

resource "aws_scheduler_schedule" "cobros" {
  
  #checkov:skip=CKV_AWS_297:El mensaje del schedule es una instrucción fija sin datos personales; usa el cifrado administrado por AWS.
  
  name                         = "${var.name_prefix}-reintento-cobros"
  description                  = "Avisa al servicio de pagos que reintente los cobros pendientes."
  schedule_expression          = "rate(5 minutes)"
  schedule_expression_timezone = "America/Lima"

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_sqs_queue.cobros.arn
    role_arn = aws_iam_role.scheduler.arn
    input    = jsonencode({ tipo = "reintentar_cobros", ventana_horas = 2 })
  }
}

resource "aws_scheduler_schedule" "redrive" {
 
  #checkov:skip=CKV_AWS_297:El mensaje del schedule es una instrucción fija sin datos personales; usa el cifrado administrado por AWS.
 
  for_each = aws_sqs_queue.dlq

  name                         = "${var.name_prefix}-reprocesar-${each.key}"
  description                  = "Devuelve cada hora los mensajes de la DLQ de ${each.key} a su cola."
  schedule_expression          = "rate(1 hour)"
  schedule_expression_timezone = "America/Lima"

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:sqs:startMessageMoveTask"
    role_arn = aws_iam_role.scheduler.arn
    input    = jsonencode({ SourceArn = each.value.arn })
  }
}