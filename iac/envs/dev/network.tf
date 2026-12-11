module "network" {
  source = "../../modules/network"

  name_prefix = local.name_prefix
  kms_key_arn = module.kms.key_arn
}

output "vpc_id" {
  description = "ID de la VPC."
  value       = module.network.vpc_id
}