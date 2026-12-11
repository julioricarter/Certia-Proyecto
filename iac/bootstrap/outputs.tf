output "state_bucket" {
  description = "Valor de la variable TF_STATE_BUCKET en GitHub."
  value       = aws_s3_bucket.state.bucket
}

output "state_region" {
  description = "Valor de la variable TF_STATE_REGION en GitHub."
  value       = var.aws_region
}

output "github_deploy_role_arns" {
  description = "Valor de la variable AWS_ROLE_ARN de cada Environment de GitHub."
  value       = { for env, role in aws_iam_role.github_deploy : env => role.arn }
}