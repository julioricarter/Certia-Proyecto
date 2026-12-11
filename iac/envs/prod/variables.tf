variable "aws_region" {
  description = "Región AWS donde se despliega la plataforma (Ohio)."
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Nombre del proyecto."
  type        = string
  default     = "certia"
}

variable "environment" {
  description = "Entorno de despliegue."
  type        = string
  default     = "prod"
}
