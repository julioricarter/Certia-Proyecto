# ---------------------------------------------------------------------------
# Amazon DynamoDB: conexiones abiertas de cada hogar. Cada registro se borra
# solo cuando vence (TTL), y el índice permite buscar por hogar.
# ---------------------------------------------------------------------------
resource "aws_dynamodb_table" "conexiones" {
  name         = "${var.name_prefix}-conexiones"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "connection_id"

  attribute {
    name = "connection_id"
    type = "S"
  }

  attribute {
    name = "hogar_id"
    type = "S"
  }

  global_secondary_index {
    name            = "por-hogar"
    hash_key        = "hogar_id"
    projection_type = "KEYS_ONLY"
  }

  ttl {
    attribute_name = "expira_en"
    enabled        = true
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = var.kms_key_arn
  }
}
