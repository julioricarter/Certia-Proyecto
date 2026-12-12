module "waf" {
  source = "../../modules/waf"

  providers = {
    aws = aws.us_east_1
  }

  name_prefix = local.name_prefix
}

output "waf_web_acl_arn" {
  description = "ARN de la Web ACL del WAF."
  value       = module.waf.web_acl_arn
}