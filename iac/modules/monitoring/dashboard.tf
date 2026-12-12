# ---------------------------------------------------------------------------
# Panel de CloudWatch con el estado de la plataforma.
# ---------------------------------------------------------------------------
data "aws_region" "current" {}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.name_prefix}-plataforma"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Solicitudes y errores 5xx del ALB"
          region = data.aws_region.current.name
          stat   = "Sum"
          period = 60
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix],
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Tiempo de respuesta p95 por servicio (s)"
          region = data.aws_region.current.name
          stat   = "p95"
          period = 60
          metrics = [
            for name, tg in var.target_group_arn_suffixes :
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", tg, { label = name }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "CPU de los servicios de ECS (%)"
          region = data.aws_region.current.name
          stat   = "Average"
          period = 60
          metrics = [
            for name, svc in var.ecs_service_names :
            ["AWS/ECS", "CPUUtilization", "ClusterName", var.ecs_cluster_name, "ServiceName", svc, { label = name }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "Mensajes en las DLQ"
          region = data.aws_region.current.name
          stat   = "Maximum"
          period = 60
          metrics = [
            for name, q in var.dlq_names :
            ["AWS/SQS", "ApproximateNumberOfMessagesVisible", "QueueName", q, { label = name }]
          ]
        }
      },
    ]
  })
}
