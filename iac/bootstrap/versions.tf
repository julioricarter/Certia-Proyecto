terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Los valores llegan con -backend-config=backend.hcl (ver backend.hcl.example).
  backend "s3" {}
}