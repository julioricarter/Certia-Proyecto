variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC donde se crean los security groups."
  type        = string
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS que cifra los secretos."
  type        = string
}

variable "alb_listener_port" {
  description = "Puerto por el que CloudFront llega al ALB (80 sin dominio propio, 443 con certificado)."
  type        = number
  default     = 80
}

variable "app_port" {
  description = "Puerto en el que escuchan los contenedores de ECS."
  type        = number
  default     = 8080
}

variable "db_port" {
  description = "Puerto de PostgreSQL."
  type        = number
  default     = 5432
}

variable "external_secrets" {
  description = "Credenciales de servicios externos que se guardan en Secrets Manager."
  type        = map(string)
  default = {
    culqi        = "Claves de la pasarela de pagos Culqi"
    antecedentes = "Clave de la API del servicio de antecedentes"
  }
}