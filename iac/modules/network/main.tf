data "aws_region" "current" {}

locals {
  zonas = { for i, az in var.availability_zones : az => i }
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.name_prefix}-vpc"
  }
}

resource "aws_default_security_group" "main" {
  vpc_id = aws_vpc.main.id
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.name_prefix}-igw"
  }
}

resource "aws_subnet" "public" {
  for_each = local.zonas

  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.key
  cidr_block              = var.public_subnet_cidrs[each.value]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name_prefix}-publica-${each.key}"
    Capa = "publica"
  }
}

resource "aws_subnet" "app" {
  for_each = local.zonas

  vpc_id            = aws_vpc.main.id
  availability_zone = each.key
  cidr_block        = var.app_subnet_cidrs[each.value]

  tags = {
    Name = "${var.name_prefix}-app-${each.key}"
    Capa = "aplicacion"
  }
}

resource "aws_subnet" "data" {
  for_each = local.zonas

  vpc_id            = aws_vpc.main.id
  availability_zone = each.key
  cidr_block        = var.data_subnet_cidrs[each.value]

  tags = {
    Name = "${var.name_prefix}-datos-${each.key}"
    Capa = "datos"
  }
}