# ---------------------------------------------------------------------------
# Application Load Balancer en las dos zonas. Revisa cada tarea cada 10 s y la
# retira tras 2 revisiones fallidas, unos 20 segundos (RNF-04).
# ---------------------------------------------------------------------------
locals {
  https = var.certificate_arn != ""
}

resource "aws_lb" "main" {
  #checkov:skip=CKV_AWS_91:Los accesos ya quedan en los registros de CloudFront y del WAF; no se justifica otro bucket solo para el ALB.
  #checkov:skip=CKV_AWS_150:El ALB se destruye después de cada despliegue de evidencia.
  #checkov:skip=CKV2_AWS_20:Sin dominio propio no hay certificado para redirigir a HTTPS; CloudFront ya fuerza HTTPS al usuario.
  #checkov:skip=CKV2_AWS_28:El WAF protege a CloudFront, que es la única entrada al ALB (su security group solo acepta CloudFront).
  name                       = "${var.name_prefix}-alb"
  load_balancer_type         = "application"
  internal                   = false
  security_groups            = [var.alb_security_group_id]
  subnets                    = var.public_subnet_ids
  drop_invalid_header_fields = true
  idle_timeout               = 60
  enable_deletion_protection = false
}

resource "aws_lb_target_group" "service" {
  #checkov:skip=CKV_AWS_378:El tráfico del ALB a las tareas viaja solo dentro de las subredes privadas de la VPC.
  for_each = var.services

  name                 = "${var.name_prefix}-${each.key}"
  port                 = var.app_port
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = var.vpc_id
  deregistration_delay = 30

  health_check {
    path                = var.health_check_path
    matcher             = "200"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}