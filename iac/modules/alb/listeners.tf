# ---------------------------------------------------------------------------
# Listener: HTTPS con el certificado de ACM si hay dominio propio; si no, HTTP
# desde CloudFront (el usuario siempre entra por HTTPS a CloudFront).
# ---------------------------------------------------------------------------
resource "aws_lb_listener" "https" {
  count = local.https ? 1 : 0

  load_balancer_arn = aws_lb.main.arn
  port              = var.listener_port
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "application/json"
      message_body = "{\"error\":\"ruta no encontrada\"}"
      status_code  = "404"
    }
  }
}

resource "aws_lb_listener" "http" {
  #checkov:skip=CKV_AWS_2:Solo existe mientras no haya dominio propio; el usuario llega por HTTPS a CloudFront y este tramo solo acepta a CloudFront.
  #checkov:skip=CKV_AWS_103:Solo existe mientras no haya dominio propio; con certificado se usa el listener HTTPS con TLS 1.2 o superior.
  #checkov:skip=CKV2_AWS_20:Sin dominio propio no hay certificado para redirigir a HTTPS; CloudFront ya fuerza HTTPS al usuario.
  count = local.https ? 0 : 1

  load_balancer_arn = aws_lb.main.arn
  port              = var.listener_port
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "application/json"
      message_body = "{\"error\":\"ruta no encontrada\"}"
      status_code  = "404"
    }
  }
}

locals {
  listener_arn = local.https ? aws_lb_listener.https[0].arn : aws_lb_listener.http[0].arn
  prioridades  = { solicitudes = 10, asignacion = 20, pagos = 30 }
}

resource "aws_lb_listener_rule" "service" {
  for_each = var.services

  listener_arn = local.listener_arn
  priority     = lookup(local.prioridades, each.key, 100)

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.service[each.key].arn
  }

  condition {
    path_pattern {
      values = [each.value]
    }
  }
}