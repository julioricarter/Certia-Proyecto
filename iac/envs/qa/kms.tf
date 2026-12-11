module "kms" {
  source = "../../modules/kms"

  name_prefix = local.name_prefix
}

output "kms_key_arn" {
  description = "ARN de la llave KMS de la plataforma."
  value       = module.kms.key_arn
}