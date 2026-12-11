# ---------------------------------------------------------------------------
# AWS Secrets Manager: claves de Culqi y del servicio de antecedentes.
# El valor se carga a mano en la consola; nunca se escribe en el código (RNF-18).
# La contraseña de RDS la gestiona el módulo data.
# ---------------------------------------------------------------------------
resource "aws_secretsmanager_secret" "external" {
  #checkov:skip=CKV2_AWS_57:Son claves emitidas por Culqi y por el servicio de antecedentes; solo esos proveedores pueden rotarlas.
  for_each = var.external_secrets

  name                    = "${var.name_prefix}/${each.key}"
  description             = each.value
  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = 0
}