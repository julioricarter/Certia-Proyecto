# ---------------------------------------------------------------------------
# Escalado: agrega tareas cuando la CPU supera el 60 % (RNF-08) y de 00:00 a
# 06:00 (hora de Lima) baja al mínimo de una tarea por zona (RNF-10).
# ---------------------------------------------------------------------------
resource "aws_appautoscaling_target" "service" {
  for_each = var.services

  service_namespace  = "ecs"
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.service[each.key].name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = each.value.min_tasks
  max_capacity       = each.value.max_tasks
}

resource "aws_appautoscaling_policy" "cpu" {
  for_each = var.services

  name               = "${var.name_prefix}-${each.key}-cpu"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.service[each.key].service_namespace
  resource_id        = aws_appautoscaling_target.service[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.service[each.key].scalable_dimension

  target_tracking_scaling_policy_configuration {
    target_value       = var.cpu_target_percent
    scale_out_cooldown = 60
    scale_in_cooldown  = 300

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}

resource "aws_appautoscaling_scheduled_action" "night" {
  for_each = var.services

  name               = "${var.name_prefix}-${each.key}-noche"
  service_namespace  = aws_appautoscaling_target.service[each.key].service_namespace
  resource_id        = aws_appautoscaling_target.service[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.service[each.key].scalable_dimension
  schedule           = "cron(0 0 * * ? *)"
  timezone           = "America/Lima"

  scalable_target_action {
    min_capacity = var.night_min_tasks
    max_capacity = each.value.max_tasks
  }
}

resource "aws_appautoscaling_scheduled_action" "day" {
  for_each = var.services

  name               = "${var.name_prefix}-${each.key}-dia"
  service_namespace  = aws_appautoscaling_target.service[each.key].service_namespace
  resource_id        = aws_appautoscaling_target.service[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.service[each.key].scalable_dimension
  schedule           = "cron(0 6 * * ? *)"
  timezone           = "America/Lima"

  scalable_target_action {
    min_capacity = each.value.min_tasks
    max_capacity = each.value.max_tasks
  }
}