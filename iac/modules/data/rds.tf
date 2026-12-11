locals {
  db_identifier = "${var.name_prefix}-postgres"
}

resource "aws_db_subnet_group" "main" {
  name        = "${var.name_prefix}-datos"
  description = "Subredes privadas de datos de ${var.name_prefix}"
  subnet_ids  = var.data_subnet_ids
}

resource "aws_db_parameter_group" "main" {
  name        = "${var.name_prefix}-postgres${var.db_engine_version}"
  family      = "postgres${var.db_engine_version}"
  description = "Parametros de PostgreSQL de ${var.name_prefix}"

  # Solo conexiones cifradas con TLS.
  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }

  # Registra las consultas que tardan más de 1 segundo.
  parameter {
    name  = "log_min_duration_statement"
    value = "1000"
  }

  parameter {
    name  = "log_statement"
    value = "ddl"
  }
}

# Se crea antes que la instancia para que los registros queden cifrados y con retención.
resource "aws_cloudwatch_log_group" "postgresql" {
  name              = "/aws/rds/instance/${local.db_identifier}/postgresql"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
}

data "aws_iam_policy_document" "rds_monitoring_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "rds_monitoring" {
  name               = "${var.name_prefix}-rds-monitoring"
  assume_role_policy = data.aws_iam_policy_document.rds_monitoring_assume.json
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_db_instance" "main" {
  #checkov:skip=CKV_AWS_293:La base se destruye después de cada despliegue de evidencia; la protección se activa con la variable deletion_protection.
  #checkov:skip=CKV_AWS_353:Performance Insights no está disponible en la clase db.t4g.micro usada para la evidencia.
  #checkov:skip=CKV_AWS_354:Performance Insights no está disponible en la clase db.t4g.micro usada para la evidencia.
  identifier     = local.db_identifier
  engine         = "postgres"
  engine_version = var.db_engine_version
  instance_class = var.db_instance_class

  db_name  = "certia"
  username = "certia_admin"
  port     = 5432

  # La contraseña la genera RDS y la guarda en Secrets Manager con rotación
  # automática; nunca aparece en el código ni en el estado (RNF-18).
  manage_master_user_password   = true
  master_user_secret_kms_key_id = var.kms_key_arn

  allocated_storage     = var.db_allocated_storage
  max_allocated_storage = var.db_max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = var.kms_key_arn

  multi_az               = var.db_multi_az
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.db_security_group_id]
  publicly_accessible    = false
  parameter_group_name   = aws_db_parameter_group.main.name

  iam_database_authentication_enabled = true
  auto_minor_version_upgrade          = true
  copy_tags_to_snapshot               = true
  backup_retention_period             = var.db_backup_retention_days
  enabled_cloudwatch_logs_exports     = ["postgresql"]
  monitoring_interval                 = 60
  monitoring_role_arn                 = aws_iam_role.rds_monitoring.arn

  deletion_protection = var.deletion_protection
  skip_final_snapshot = true
  apply_immediately   = true

  depends_on = [aws_cloudwatch_log_group.postgresql]
}