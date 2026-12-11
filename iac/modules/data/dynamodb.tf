resource "aws_dynamodb_table" "verificaciones" {
  name         = "${var.name_prefix}-verificaciones"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "tecnico_id"

  attribute {
    name = "tecnico_id"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = var.kms_key_arn
  }

  deletion_protection_enabled = var.deletion_protection
}