terraform {
  required_version = ">= 1.5.0"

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

locals {
  project_name     = "lesson-7"
  eks_cluster_name = "${local.project_name}-eks"

  availability_zones = [
    "eu-north-1a",
    "eu-north-1b",
    "eu-north-1c"
  ]

  public_subnets = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]

  private_subnets = [
    "10.0.4.0/24",
    "10.0.5.0/24",
    "10.0.6.0/24"
  ]
}

module "vpc" {
  source = "./modules/vpc"

  vpc_name           = "${local.project_name}-vpc"
  vpc_cidr_block     = "10.0.0.0/16"
  availability_zones = local.availability_zones
  public_subnets     = local.public_subnets
  private_subnets    = local.private_subnets
  eks_cluster_name   = local.eks_cluster_name
}

module "ecr" {
  source = "./modules/ecr"

  ecr_name     = "${local.project_name}-django"
  scan_on_push = true
}

module "eks" {
  source = "./modules/eks"

  cluster_name       = local.eks_cluster_name
  cluster_version    = "1.37"
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids

  node_instance_type = "t3.small"
  node_desired_size  = 2
  node_min_size      = 2
  node_max_size      = 3

  public_access_cidrs = [
    "91.210.251.8/32"
  ]
}

module "s3_backend" {
  source = "./modules/s3-backend"

  bucket_name = "annakotenko-devops-lesson-7-tfstate-215493805618"
  table_name  = "lesson-7-terraform-locks"
}
