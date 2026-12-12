# ---------------------------------------------------------------------------
# Alarmas con acción automática (RNF-25): detectan en 1 minuto una latencia
# mayor a 2 s y agregan tareas; también vigilan errores, CPU y DLQ.
# ---------------------------------------------------------------------------

# Más del 1 % de solicitudes con error 5xx en 5 minutos.
resource "aws_cloudwatch_metric_alarm" "errores_5xx" {
  alarm_name          = "${var.name_prefix}-errores-5xx"
  alarm_description   = "Más del ${var.error_rate_percent} % de las solicitudes falla en 5 minutos."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = var.error_rate_percent
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarmas.arn]
  ok_actions          = [aws_sns_topic.alarmas.arn]

  metric_query {
    id          = "porcentaje"
    expression  = "IF(solicitudes > 0, 100 * errores / solicitudes, 0)"
    label       = "Porcentaje de errores 5xx"
    return_data = true
  }

  metric_query {
    id = "errores"

    metric {
      namespace   = "AWS/ApplicationELB"
      metric_name = "HTTPCode_Target_5XX_Count"
      period      = 300
      stat        = "Sum"
      dimensions  = { LoadBalancer = var.alb_arn_suffix }
    }
  }

  metric_query {
    id = "solicitudes"

    metric {
      namespace   = "AWS/ApplicationELB"
      metric_name = "RequestCount"
      period      = 300
      stat        = "Sum"
      dimensions  = { LoadBalancer = var.alb_arn_suffix }
    }
  }
}

# Si un servicio responde lento, se agregan 2 tareas de inmediato.
resource "aws_appautoscaling_policy" "latencia" {
  for_each = var.ecs_autoscaling_resource_ids

  name               = "${var.name_prefix}-${each.key}-latencia"
  policy_type        = "StepScaling"
  service_namespace  = "ecs"
  resource_id        = each.value
  scalable_dimension = "ecs:service:DesiredCount"

  step_scaling_policy_configuration {
    adjustment_type         = "ChangeInCapacity"
    cooldown                = 120
    metric_aggregation_type = "Maximum"

    step_adjustment {
      metric_interval_lower_bound = 0
      scaling_adjustment          = 2
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "latencia" {
  for_each = var.target_group_arn_suffixes

  alarm_name          = "${var.name_prefix}-${each.key}-latencia"
  alarm_description   = "El percentil 95 del servicio ${each.key} supera ${var.latency_seconds} s."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "TargetResponseTime"
  extended_statistic  = "p95"
  period              = 60
  evaluation_periods  = 1
  threshold           = var.latency_seconds
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarmas.arn, aws_appautoscaling_policy.latencia[each.key].arn]

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = each.value
  }
}

# Si un servicio deja de enviar métricas 5 minutos, se trata como una falla.
resource "aws_cloudwatch_metric_alarm" "cpu" {
  for_each = var.ecs_service_names

  alarm_name          = "${var.name_prefix}-${each.key}-cpu"
  alarm_description   = "CPU del servicio ${each.key} sobre 85 % o sin métricas por 5 minutos."
  namespace           = "AWS/ECS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 5
  threshold           = 85
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "breaching"
  alarm_actions       = [aws_sns_topic.alarmas.arn]

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = each.value
  }
}

# Cualquier mensaje en una DLQ avisa al equipo; el Scheduler lo reprocesa cada hora.
resource "aws_cloudwatch_metric_alarm" "dlq" {
  for_each = var.dlq_names

  alarm_name          = "${var.name_prefix}-${each.key}-dlq"
  alarm_description   = "Hay mensajes en la DLQ de ${each.key}."
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarmas.arn]

  dimensions = {
    QueueName = each.value
  }
}
