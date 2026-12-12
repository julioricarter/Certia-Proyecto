locals {
  zonas_nat = var.single_nat_gateway ? { (var.availability_zones[0]) = 0 } : local.zonas
}

resource "aws_eip" "nat" {
  for_each = local.zonas_nat

  domain = "vpc"

  tags = {
    Name = "${var.name_prefix}-nat-${each.key}"
  }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_nat_gateway" "main" {
  for_each = local.zonas_nat

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = {
    Name = "${var.name_prefix}-nat-${each.key}"
  }
}