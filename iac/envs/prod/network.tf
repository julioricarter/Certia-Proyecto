variable "single_nat_gateway" {
  description = "true: una sola NAT compartida (dev y qa). false: una NAT por zona (prod)."
  type        = bool
  default     = false
}

variable "interface_endpoints" {
  description = "VPC Endpoints de interfaz. Vacío: ECS sale a los servicios de AWS por la NAT."
  type        = list(string)
  default     = ["sns", "sqs", "execute-api", "secretsmanager", "ecr.api", "ecr.dkr", "logs"]
}

module "network" {
  source = "../../modules/network"

  name_prefix         = local.name_prefix
  kms_key_arn         = module.kms.key_arn
  single_nat_gateway  = var.single_nat_gateway
  interface_endpoints = var.interface_endpoints
}

output "vpc_id" {
  description = "ID de la VPC."
  value       = module.network.vpc_id
}