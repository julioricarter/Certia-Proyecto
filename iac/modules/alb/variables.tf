variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC."
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs de las subredes públicas (una por zona)."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ID del security group del ALB."
  type        = string
}

variable "listener_port" {
  description = "Puerto del listener (80 sin dominio propio, 443 con certificado)."
  type        = number
  default     = 80
}

variable "certificate_arn" {
  description = "ARN del certificado de ACM en us-east-2. Vacío mientras no haya dominio propio."
  type        = string
  default     = ""
}

variable "app_port" {
  description = "Puerto en el que escuchan los contenedores."
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "Ruta que el ALB revisa en cada tarea."
  type        = string
  default     = "/health"
}

variable "services" {
  description = "Servicios de ECS y la ruta de la API que atiende cada uno."
  type        = map(string)
  default = {
    solicitudes = "/api/solicitudes*"
    asignacion  = "/api/asignacion*"
    pagos       = "/api/pagos*"
  }
}