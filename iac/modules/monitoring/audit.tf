# ---------------------------------------------------------------------------
# Auditoría (RNF-17): accesos a antecedentes y cambios en pagos, conservados
# 1 año y cifrados con KMS. Los eventos de CloudWatch Logs no se pueden editar
# y la aplicación no puede borrar el grupo ni acortar su retención.
# ---------------------------------------------------------------------------
resource "aws_cloudwatch_log_group" "auditoria" {
  name              = "/certia/${var.name_prefix}/auditoria"
  retention_in_days = var.audit_retention_days
  kms_key_id        = var.kms_key_arn
}

data "aws_iam_policy_document" "auditoria" {
  statement {
    sid       = "EscribirLaAuditoria"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.auditoria.arn}:*"]
  }

  statement {
    sid    = "ImpedirBorrarOAcortarLaAuditoria"
    effect = "Deny"
    actions = [
      "logs:DeleteLogGroup",
      "logs:DeleteLogStream",
      "logs:PutRetentionPolicy",
      "logs:DeleteRetentionPolicy",
    ]
    resources = [aws_cloudwatch_log_group.auditoria.arn, "${aws_cloudwatch_log_group.auditoria.arn}:*"]
  }
}

resource "aws_iam_role_policy" "auditoria" {
  name   = "${var.name_prefix}-ecs-auditoria"
  role   = var.ecs_task_role_name
  policy = data.aws_iam_policy_document.auditoria.json
}
