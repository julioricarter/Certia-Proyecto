# ---------------------------------------------------------------------------
# Ambiente qa: misma red y tamaños de servicio que prod para probar igual,
# pero con una NAT, base de datos en una zona y menos tareas.
# ---------------------------------------------------------------------------

# Red: una sola NAT y los mismos VPC Endpoints que prod.
single_nat_gateway  = true
interface_endpoints = ["sns", "sqs", "execute-api", "secretsmanager", "ecr.api", "ecr.dkr", "logs"]

# Base de datos: una sola zona, la instancia más pequeña.
db_instance_class        = "db.t4g.micro"
db_multi_az              = false
db_backup_retention_days = 3

# Servicios: mismo tamaño que prod, 1 tarea mínima y hasta 4.
ecs_services = {
  solicitudes = { cpu = 512, memory = 1024, min_tasks = 1, max_tasks = 4 }
  asignacion  = { cpu = 512, memory = 1024, min_tasks = 1, max_tasks = 4 }
  pagos       = { cpu = 256, memory = 512, min_tasks = 1, max_tasks = 2 }
}
ecs_night_min_tasks    = 1
app_log_retention_days = 90

# Sin dominio propio: Ya que la web queda en *.cloudfront.net.
domain_name = ""

# Correo
sender_email = "pacc2605+qa@gmail.com"
alarm_email  = ""