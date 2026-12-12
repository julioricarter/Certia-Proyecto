# ---------------------------------------------------------------------------
# Datos: RDS PostgreSQL y DynamoDB de verificaciones
# ---------------------------------------------------------------------------
variable "db_instance_class" {
  description = "Tamaño de la instancia de RDS."
  type        = string
  default     = "db.t4g.micro"
}

variable "db_multi_az" {
  description = "Réplica en la otra zona con cambio automático (prod, RNF-02)."
  type        = bool
  default     = true
}

variable "db_backup_retention_days" {
  description = "Días de respaldos automáticos propios de RDS."
  type        = number
  default     = 7
}

module "data" {
  source = "../../modules/data"

  name_prefix              = local.name_prefix
  data_subnet_ids          = module.network.data_subnet_ids
  db_security_group_id     = module.security.db_security_group_id
  kms_key_arn              = module.kms.key_arn
  db_instance_class        = var.db_instance_class
  db_multi_az              = var.db_multi_az
  db_backup_retention_days = var.db_backup_retention_days
}

output "db_address" {
  description = "Dirección de la base de datos."
  value       = module.data.db_address
}