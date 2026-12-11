variable "aws_region" {
  description = "Región AWS donde se despliega el laboratorio (misma del bucket de estado)."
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
  default     = "dev"
}
