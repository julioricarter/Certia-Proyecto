output "state_bucket" {
  description = "Valor de la variable TF_STATE_BUCKET en GitHub."
  value       = aws_s3_bucket.state.bucket
}

output "state_region" {
  description = "Valor de la variable TF_STATE_REGION en GitHub."
  value       = var.aws_region
}