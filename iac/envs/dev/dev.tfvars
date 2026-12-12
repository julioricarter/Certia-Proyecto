# ---------------------------------------------------------------------------
# Ambiente dev: Lo mínimo para comprobar que todo funciona, al menor costo.
# ---------------------------------------------------------------------------

# Red: una sola NAT y sin VPC Endpoints de interfaz (todo sale por la NAT).
single_nat_gateway  = true
interface_endpoints = []

# Base de datos: una sola zona, la instancia más pequeña.
db_instance_class        = "db.t4g.micro"
db_multi_az              = false
db_backup_retention_days = 1

# Servicios: la mitad de CPU y memoria, 1 tarea mínima y 2 máximas.
ecs_services = {
  solicitudes = { cpu = 256, memory = 512, min_tasks = 1, max_tasks = 2 }
  asignacion  = { cpu = 256, memory = 512, min_tasks = 1, max_tasks = 2 }
  pagos       = { cpu = 256, memory = 512, min_tasks = 1, max_tasks = 2 }
}
ecs_night_min_tasks    = 1
app_log_retention_days = 30

# Sin dominio propio: Ya que la web queda en *.cloudfront.net.
domain_name = ""

# Correo
sender_email = "pacc2605+dev@gmail.com"
alarm_email  = ""