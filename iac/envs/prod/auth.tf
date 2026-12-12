variable "user_groups" {
  description = "Grupos del User Pool de Cognito (roles de la plataforma)."
  type        = list(string)
  default     = ["hogar", "tecnico", "administrador"]
}

variable "cognito_deletion_protection" {
  description = "Protección contra borrado del User Pool (ACTIVE o INACTIVE)."
  type        = string
  default     = "INACTIVE"
}

module "auth" {
  source = "../../modules/auth"

  name_prefix         = local.name_prefix
  user_groups         = var.user_groups
  deletion_protection = var.cognito_deletion_protection
}

output "cognito_user_pool_id" {
  description = "ID del User Pool de Cognito."
  value       = module.auth.user_pool_id
}

output "cognito_client_id" {
  description = "ID del app client de Cognito."
  value       = module.auth.user_pool_client_id
}