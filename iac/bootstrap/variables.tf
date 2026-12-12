variable "aws_region" {
  description = "Región del bucket del estado (la misma de la plataforma)."
  type        = string
  default     = "us-east-2"
}

variable "aws_account_id" {
  description = "ID de 12 dígitos de la cuenta AWS donde se despliega Certia."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id debe tener exactamente 12 dígitos."
  }
}

variable "project_name" {
  description = "Nombre del proyecto, usado como prefijo."
  type        = string
  default     = "certia"
}

variable "github_owner" {
  description = "Dueño del repositorio en GitHub."
  type        = string
  default     = "julioricarter"
}

variable "github_repo" {
  description = "Nombre del repositorio en GitHub."
  type        = string
  default     = "Certia-Proyecto"
}

variable "github_owner_id" {
  description = "ID numérico del dueño; GitHub lo incluye en la identidad OIDC del repositorio."
  type        = string
  default     = "241722762"
}

variable "github_repo_id" {
  description = "ID numérico del repositorio; GitHub lo incluye en su identidad OIDC."
  type        = string
  default     = "1440880492"
}

variable "environments" {
  description = "Ambientes de GitHub que pueden desplegar; cada uno recibe su propio rol."
  type        = list(string)
  default     = ["dev", "qa", "prod"]
}