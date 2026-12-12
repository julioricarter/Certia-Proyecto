# ---------------------------------------------------------------------------
# Ambiente prod: la arquitectura completa del diagrama y del informe.
# ---------------------------------------------------------------------------

# Red: una NAT por zona y todos los VPC Endpoints.
single_nat_gateway  = false
interface_endpoints = ["sns", "sqs", "execute-api", "secretsmanager", "ecr.api", "ecr.dkr", "logs"]

# Base de datos: Multi-AZ con cambio automático y una instancia mayor.
db_instance_class        = "db.t4g.small"
db_multi_az              = true
db_backup_retention_days = 7

# Servicios: tamaños y escalado de la Tabla 2 del informe; una tarea por zona
# como mínimo, también de madrugada.
ecs_services = {
  solicitudes = { cpu = 512, memory = 1024, min_tasks = 2, max_tasks = 20 }
  asignacion  = { cpu = 512, memory = 1024, min_tasks = 2, max_tasks = 10 }
  pagos       = { cpu = 256, memory = 512, min_tasks = 2, max_tasks = 6 }
}
ecs_night_min_tasks    = 2
app_log_retention_days = 365

# Dominio propio registrado en Route 53: certificado de ACM y registros A/AAAA.
domain_name = "certia-upao.click"

# Correos
sender_email = "pacc2605+prod@gmail.com"
alarm_email  = "pacc2605@gmail.com"