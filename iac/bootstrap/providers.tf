provider "aws" {
  region = var.aws_region

  # Evita aplicar el bootstrap por error en otra cuenta.
  allowed_account_ids = [var.aws_account_id]

  default_tags {
    tags = {
      Project   = var.project_name
      Component = "bootstrap"
      ManagedBy = "terraform"
    }
  }
}