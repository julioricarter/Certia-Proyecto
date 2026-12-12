variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "vpc_cidr" {
  description = "Rango de direcciones de la VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Zonas de disponibilidad que usa la VPC (dos, según el diagrama)."
  type        = list(string)
  default     = ["us-east-2a", "us-east-2b"]
}

variable "public_subnet_cidrs" {
  description = "Subredes públicas (solo NAT y ALB), una por zona."
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "app_subnet_cidrs" {
  description = "Subredes privadas de aplicación (ECS Fargate), una por zona."
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "data_subnet_cidrs" {
  description = "Subredes privadas de datos (RDS), una por zona."
  type        = list(string)
  default     = ["10.0.20.0/24", "10.0.21.0/24"]
}

variable "single_nat_gateway" {
  description = "true: una sola NAT compartida por las dos zonas (dev y qa, más barato). false: una NAT por zona (prod, RNF-01)."
  type        = bool
  default     = false
}

variable "interface_endpoints" {
  description = "Servicios a los que ECS llega por la red interna de AWS (VPC Endpoints de interfaz)."
  type        = list(string)
  default     = ["sns", "sqs", "execute-api", "secretsmanager", "ecr.api", "ecr.dkr", "logs"]
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS que cifra los registros de tráfico."
  type        = string
}

variable "flow_log_retention_days" {
  description = "Días de retención de los registros de tráfico de la VPC."
  type        = number
  default     = 365
}