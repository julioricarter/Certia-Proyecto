variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "user_groups" {
  description = "Grupos del User Pool de Cognito (roles de la plataforma)."
  type        = list(string)
}

variable "token_validity_minutes" {
  description = "Minutos de validez del access token y del ID token (RNF-14)."
  type        = number
  default     = 60
}

variable "deletion_protection" {
  description = "ACTIVE impide borrar el User Pool; INACTIVE permite el destroy después de la evidencia."
  type        = string
  default     = "INACTIVE"

  validation {
    condition     = contains(["ACTIVE", "INACTIVE"], var.deletion_protection)
    error_message = "deletion_protection debe ser ACTIVE o INACTIVE."
  }
}