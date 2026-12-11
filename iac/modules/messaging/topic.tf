resource "aws_sns_topic" "eventos" {
  name              = "${var.name_prefix}-eventos"
  kms_master_key_id = var.kms_key_arn
}