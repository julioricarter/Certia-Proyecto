# ---------------------------------------------------------------------------
# Permisos de los servicios de ECS: Para publicar eventos y atender cobros pendientes.
# ---------------------------------------------------------------------------
data "aws_iam_policy_document" "ecs_messaging" {
  statement {
    sid       = "PublicarEventosDelServicio"
    effect    = "Allow"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.eventos.arn]
  }

  statement {
    sid       = "AtenderCobrosPendientes"
    effect    = "Allow"
    actions   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
    resources = [aws_sqs_queue.cobros.arn]
  }

  statement {
    sid       = "UsarLaLlaveDeLaPlataforma"
    effect    = "Allow"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey"]
    resources = [var.kms_key_arn]
  }
}

resource "aws_iam_role_policy" "ecs_messaging" {
  name   = "${var.name_prefix}-ecs-mensajeria"
  role   = var.ecs_task_role_name
  policy = data.aws_iam_policy_document.ecs_messaging.json
}