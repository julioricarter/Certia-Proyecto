# ---------------------------------------------------------------------------
# Bóvedas de AWS Backup: la principal en us-east-2 y la copia en us-east-1,
# en otra ubicación geográfica (RNF-21), bloqueada para que ningún respaldo
# se modifique ni se borre antes de los 35 días (RNF-24).
# ---------------------------------------------------------------------------
resource "aws_backup_vault" "principal" {
  name          = "${var.name_prefix}-principal"
  kms_key_arn   = var.kms_key_arn
  force_destroy = true
}

# La copia necesita una llave propia en us-east-1: las llaves KMS son regionales.
resource "aws_kms_key" "copia" {
  provider = aws.us_east_1

  description             = "Llave de la bóveda de copia de ${var.name_prefix}"
  enable_key_rotation     = true
  deletion_window_in_days = 7

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AdministrarLaLlaveDesdeLaCuenta"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
    ]
  })
}

resource "aws_kms_alias" "copia" {
  provider = aws.us_east_1

  name          = "alias/${var.name_prefix}-backup-copia"
  target_key_id = aws_kms_key.copia.key_id
}

resource "aws_backup_vault" "copia" {
  provider = aws.us_east_1

  name          = "${var.name_prefix}-copia"
  kms_key_arn   = aws_kms_key.copia.arn
  force_destroy = true
}

# Modo gobernanza: impide borrar o acortar la retención, pero permite el
# destroy después de la evidencia. En producción se usaría el modo cumplimiento.
resource "aws_backup_vault_lock_configuration" "copia" {
  provider = aws.us_east_1

  backup_vault_name  = aws_backup_vault.copia.name
  min_retention_days = var.retention_days
  max_retention_days = 365
}
