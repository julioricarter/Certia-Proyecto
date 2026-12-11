# ---------------------------------------------------------------------------
# Datos: RDS PostgreSQL Multi-AZ y DynamoDB de verificaciones
# ---------------------------------------------------------------------------
variable "db_instance_class" {
  description = "Tamaño de la instancia de RDS."
  type        = string
  default     = "db.t4g.micro"
}

module "data" {
  source = "../../modules/data"

  name_prefix          = local.name_prefix
  data_subnet_ids      = module.network.data_subnet_ids
  db_security_group_id = module.security.db_security_group_id
  kms_key_arn          = module.kms.key_arn
  db_instance_class    = var.db_instance_class
}

output "db_address" {
  description = "Dirección de la base de datos."
  value       = module.data.db_address
}