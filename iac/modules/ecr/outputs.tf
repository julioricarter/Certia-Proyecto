output "repository_urls" {
  description = "URL de cada repositorio, por servicio."
  value       = { for name, repo in aws_ecr_repository.service : name => repo.repository_url }
}

output "repository_arns" {
  description = "ARN de cada repositorio, por servicio."
  value       = { for name, repo in aws_ecr_repository.service : name => repo.arn }
}