# ---------------------------------------------------------------------------
# Tema de alarmas: CloudWatch, EventBridge y el equipo reciben los avisos.
# El aviso al equipo es informativo: la corrección la aplica cada alarma.
# ---------------------------------------------------------------------------
resource "aws_sns_topic" "alarmas" {
  name              = "${var.name_prefix}-alarmas"
  kms_master_key_id = var.kms_key_arn
}

data "aws_iam_policy_document" "alarmas" {
  statement {
    sid       = "PublicarDesdeCloudWatchYEventBridge"
    effect    = "Allow"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.alarmas.arn]

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com", "events.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

data "aws_caller_identity" "current" {}

resource "aws_sns_topic_policy" "alarmas" {
  arn    = aws_sns_topic.alarmas.arn
  policy = data.aws_iam_policy_document.alarmas.json
}

resource "aws_sns_topic_subscription" "correo" {
  count = var.alarm_email != "" ? 1 : 0

  topic_arn = aws_sns_topic.alarmas.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# Cambio de instancia primaria o falla de RDS (RNF-02).
resource "aws_cloudwatch_event_rule" "rds_failover" {
  name        = "${var.name_prefix}-rds-failover"
  description = "Avisa cuando RDS cambia a la instancia de reserva o falla."

  event_pattern = jsonencode({
    source        = ["aws.rds"]
    "detail-type" = ["RDS DB Instance Event"]
    detail = {
      SourceIdentifier = [var.db_instance_id]
      EventCategories  = ["failover", "failure"]
    }
  })
}

resource "aws_cloudwatch_event_target" "rds_failover" {
  rule = aws_cloudwatch_event_rule.rds_failover.name
  arn  = aws_sns_topic.alarmas.arn
}
