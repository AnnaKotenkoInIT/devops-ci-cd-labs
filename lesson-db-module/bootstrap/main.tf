terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = "eu-north-1"
  profile = "admin"
}

module "s3_backend" {
  source = "../modules/s3-backend"

  bucket_name = var.bucket_name
  table_name  = var.table_name
}
