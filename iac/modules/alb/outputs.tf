output "alb_arn" {
  description = "ARN del ALB."
  value       = aws_lb.main.arn
}

output "alb_arn_suffix" {
  description = "Sufijo del ARN del ALB, usado por las alarmas de CloudWatch."
  value       = aws_lb.main.arn_suffix
}

output "alb_dns_name" {
  description = "Nombre DNS del ALB, origen de la API en CloudFront."
  value       = aws_lb.main.dns_name
}

output "listener_arn" {
  description = "ARN del listener activo."
  value       = local.listener_arn
}

output "target_group_arns" {
  description = "ARN del target group de cada servicio."
  value       = { for name, tg in aws_lb_target_group.service : name => tg.arn }
}

output "target_group_arn_suffixes" {
  description = "Sufijo del ARN de cada target group, usado por las alarmas."
  value       = { for name, tg in aws_lb_target_group.service : name => tg.arn_suffix }
}