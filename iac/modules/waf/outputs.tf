output "web_acl_arn" {
  description = "ARN de la Web ACL que se asocia a CloudFront."
  value       = aws_wafv2_web_acl.main.arn
}

output "web_acl_id" {
  description = "ID de la Web ACL."
  value       = aws_wafv2_web_acl.main.id
}