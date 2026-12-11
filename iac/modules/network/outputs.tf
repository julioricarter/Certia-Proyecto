output "vpc_id" {
  description = "ID de la VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "Rango de direcciones de la VPC."
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs de las subredes públicas."
  value       = [for s in aws_subnet.public : s.id]
}

output "app_subnet_ids" {
  description = "IDs de las subredes privadas de aplicación."
  value       = [for s in aws_subnet.app : s.id]
}

output "data_subnet_ids" {
  description = "IDs de las subredes privadas de datos."
  value       = [for s in aws_subnet.data : s.id]
}