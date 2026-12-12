# ---------------------------------------------------------------------------
# Gobierno: AWS Backup diario con copia en us-east-1
# ---------------------------------------------------------------------------
module "backup" {
  source = "../../modules/backup"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name_prefix     = local.name_prefix
  kms_key_arn     = module.kms.key_arn
  db_instance_arn = module.data.db_instance_arn
  resource_arns   = [module.data.db_instance_arn, module.data.verificaciones_table_arn]
}
