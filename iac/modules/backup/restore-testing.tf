# ---------------------------------------------------------------------------
# Prueba de restauración mensual: AWS Backup restaura el último respaldo de RDS
# en un ambiente aislado y comprueba que los datos llegan completos (RNF-23).
# ---------------------------------------------------------------------------
resource "aws_backup_restore_testing_plan" "mensual" {
  name                = replace("${var.name_prefix}_prueba_mensual", "-", "_")
  schedule_expression = var.restore_test_schedule

  recovery_point_selection {
    algorithm             = "LATEST_WITHIN_WINDOW"
    include_vaults        = [aws_backup_vault.principal.arn]
    recovery_point_types  = ["SNAPSHOT"]
    selection_window_days = 7
  }
}

resource "aws_backup_restore_testing_selection" "rds" {
  name                      = "base_de_datos"
  restore_testing_plan_name = aws_backup_restore_testing_plan.mensual.name
  protected_resource_type   = "RDS"
  iam_role_arn              = aws_iam_role.backup.arn
  protected_resource_arns   = [var.db_instance_arn]
}
