variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "user_groups" {
  description = "Grupos del User Pool de Cognito (roles de la plataforma)."
  type        = list(string)
}