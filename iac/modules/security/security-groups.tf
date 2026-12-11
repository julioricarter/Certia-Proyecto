# ---------------------------------------------------------------------------
# Cadena de security groups: CloudFront -> ALB -> ECS -> RDS:5432 (RNF-16).
# Cada capa solo acepta conexiones de la capa anterior y por su puerto.
# ---------------------------------------------------------------------------
data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

resource "aws_security_group" "alb" {
  #checkov:skip=CKV2_AWS_5:Se asocia en el módulo alb; Checkov no sigue la referencia entre módulos.
  name        = "${var.name_prefix}-alb"
  description = "ALB de Certia: solo acepta trafico de CloudFront"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-alb"
  }
}

resource "aws_security_group" "ecs" {
  #checkov:skip=CKV2_AWS_5:Se asocia en el módulo ecs; Checkov no sigue la referencia entre módulos.
  name        = "${var.name_prefix}-ecs"
  description = "Tareas de ECS: solo aceptan trafico del ALB"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-ecs"
  }
}

resource "aws_security_group" "db" {
  #checkov:skip=CKV2_AWS_5:Se asocia en el módulo data; Checkov no sigue la referencia entre módulos.
  name        = "${var.name_prefix}-db"
  description = "RDS PostgreSQL: solo acepta conexiones de ECS"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-db"
  }
}

# --- ALB ---------------------------------------------------------------------
resource "aws_vpc_security_group_ingress_rule" "alb_from_cloudfront" {
  #checkov:skip=CKV_AWS_260:El origen es la lista de prefijos administrada de CloudFront, no 0.0.0.0/0; el puerto 80 solo se usa mientras no haya dominio propio.
  security_group_id = aws_security_group.alb.id
  description       = "Trafico de los servidores de origen de CloudFront"
  ip_protocol       = "tcp"
  from_port         = var.alb_listener_port
  to_port           = var.alb_listener_port
  prefix_list_id    = data.aws_ec2_managed_prefix_list.cloudfront.id
}

resource "aws_vpc_security_group_egress_rule" "alb_to_ecs" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Hacia las tareas de ECS"
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
  referenced_security_group_id = aws_security_group.ecs.id
}

# --- ECS ---------------------------------------------------------------------
resource "aws_vpc_security_group_ingress_rule" "ecs_from_alb" {
  security_group_id            = aws_security_group.ecs.id
  description                  = "Trafico del ALB"
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
  referenced_security_group_id = aws_security_group.alb.id
}

resource "aws_vpc_security_group_egress_rule" "ecs_to_db" {
  security_group_id            = aws_security_group.ecs.id
  description                  = "Hacia PostgreSQL"
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port
  referenced_security_group_id = aws_security_group.db.id
}

resource "aws_vpc_security_group_egress_rule" "ecs_to_https" {
  security_group_id = aws_security_group.ecs.id
  description       = "HTTPS hacia los VPC Endpoints, Culqi y el servicio de antecedentes"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# --- RDS ---------------------------------------------------------------------
resource "aws_vpc_security_group_ingress_rule" "db_from_ecs" {
  security_group_id            = aws_security_group.db.id
  description                  = "PostgreSQL desde las tareas de ECS"
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port
  referenced_security_group_id = aws_security_group.ecs.id
}