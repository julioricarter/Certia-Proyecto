module "ecr" {
  source = "../../modules/ecr"

  name_prefix = local.name_prefix
  kms_key_arn = module.kms.key_arn
}

output "ecr_repository_urls" {
  description = "URL de los repositorios de ECR."
  value       = module.ecr.repository_urls
}