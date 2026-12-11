variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "data_subnet_ids" {
  description = "IDs de las subredes privadas de datos (una por zona)."
  type        = list(string)
}

variable "db_security_group_id" {
  description = "ID del security group de RDS."
  type        = string
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS que cifra la base de datos, sus registros y la tabla."
  type        = string
}

variable "db_instance_class" {
  description = "Tamaño de la instancia de RDS."
  type        = string
  default     = "db.t4g.micro"
}

variable "db_allocated_storage" {
  description = "Almacenamiento inicial de RDS en GB."
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Almacenamiento máximo al que RDS puede crecer solo, en GB."
  type        = number
  default     = 100
}

variable "db_engine_version" {
  description = "Versión mayor de PostgreSQL."
  type        = string
  default     = "16"
}

variable "db_multi_az" {
  description = "Réplica síncrona en la otra zona con cambio automático (RNF-02)."
  type        = bool
  default     = true
}

variable "db_backup_retention_days" {
  description = "Días de respaldos automáticos propios de RDS (AWS Backup hace la copia de 35 días)."
  type        = number
  default     = 7
}

variable "log_retention_days" {
  description = "Días de retención de los registros de PostgreSQL."
  type        = number
  default     = 365
}

variable "deletion_protection" {
  description = "Impide borrar la base de datos; se deja en false para poder hacer destroy después de la evidencia."
  type        = bool
  default     = false
}