# ---------------------------------------------------------------------------
# Amazon ECS Fargate: servicios de solicitudes, asignación y pagos, al menos
# una tarea por zona, con rollback automático si una versión falla (RNF-04,
# RNF-05 y RNF-29).
# ---------------------------------------------------------------------------
data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

locals {
  region     = data.aws_region.current.name
  account_id = data.aws_caller_identity.current.account_id
}

resource "aws_ecs_cluster" "main" {
  name = "${var.name_prefix}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_cloudwatch_log_group" "service" {
  for_each = var.services

  name              = "/certia/${var.name_prefix}/ecs/${each.key}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
}

resource "aws_ecs_task_definition" "service" {
  for_each = var.services

  family                   = "${var.name_prefix}-${each.key}"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = each.value.cpu
  memory                   = each.value.memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name                   = each.key
      image                  = "${var.repository_urls[each.key]}:${var.image_tag}"
      essential              = true
      readonlyRootFilesystem = true
      portMappings = [
        { containerPort = var.app_port, protocol = "tcp" },
      ]
      environment = [
        { name = "SERVICIO", value = each.key },
        { name = "PUERTO", value = tostring(var.app_port) },
        { name = "VERSION", value = var.image_tag },
        { name = "DB_HOST", value = var.db_address },
        { name = "DB_PORT", value = tostring(var.db_port) },
        { name = "TOPICO_EVENTOS_ARN", value = "arn:aws:sns:${local.region}:${local.account_id}:${var.name_prefix}-eventos" },
        { name = "COLA_COBROS_URL", value = "https://sqs.${local.region}.amazonaws.com/${local.account_id}/${var.name_prefix}-cobros-pendientes" },
      ]
      secrets = [
        { name = "DB_CREDENCIALES", valueFrom = var.db_secret_arn },
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.service[each.key].name
          awslogs-region        = local.region
          awslogs-stream-prefix = each.key
        }
      }
    },
  ])
}

resource "aws_ecs_service" "service" {
  for_each = var.services

  name                              = each.key
  cluster                           = aws_ecs_cluster.main.id
  task_definition                   = aws_ecs_task_definition.service[each.key].arn
  desired_count                     = each.value.min_tasks
  launch_type                       = "FARGATE"
  platform_version                  = "LATEST"
  health_check_grace_period_seconds = 30
  propagate_tags                    = "SERVICE"

  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200

  # Si la versión nueva no supera sus revisiones, ECS vuelve sola a la anterior.
  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = var.app_subnet_ids
    security_groups  = [var.ecs_security_group_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arns[each.key]
    container_name   = each.key
    container_port   = var.app_port
  }

  # El escalado automático cambia desired_count; Terraform no lo revierte.
  lifecycle {
    ignore_changes = [desired_count]
  }
}