# Network infrastructure
module "vpc" {
  source = "./modules/vpc"

  vpc_name           = "${var.database_name}-vpc"
  vpc_cidr_block     = var.vpc_cidr_block
  public_subnets     = var.public_subnets
  private_subnets    = var.private_subnets
  availability_zones = var.availability_zones
  eks_cluster_name   = "${var.database_name}-eks"
}

# Container registry
module "ecr" {
  source = "./modules/ecr"

  ecr_name     = var.ecr_repository_name
  scan_on_push = true
}

# Kubernetes cluster
module "eks" {
  source = "./modules/eks"

  cluster_name       = "${var.database_name}-eks"
  cluster_version    = var.cluster_version
  private_subnet_ids = module.vpc.private_subnet_ids

  node_instance_type = var.node_instance_type
  node_desired_size  = var.node_desired_size
  node_min_size      = var.node_min_size
  node_max_size      = var.node_max_size

  public_access_cidrs = var.public_access_cidrs
  ecr_repository_arn  = module.ecr.repository_arn
}

# Database infrastructure
module "rds" {
  source = "./modules/rds"

  name                    = var.database_name
  use_aurora              = var.use_aurora
  engine                  = var.engine
  engine_version          = var.engine_version
  instance_class          = var.instance_class
  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_period

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  # Allow connections from private VPC subnets only.
  allowed_cidr_blocks = concat(
    var.private_subnets,
    var.allowed_cidr_blocks
  )

  parameter_group_family                 = var.parameter_group_family
  aurora_cluster_parameter_group_family  = var.aurora_cluster_parameter_group_family
  aurora_instance_parameter_group_family = var.aurora_instance_parameter_group_family

  parameter_overrides                 = var.parameter_overrides
  aurora_cluster_parameter_overrides  = var.aurora_cluster_parameter_overrides
  aurora_instance_parameter_overrides = var.aurora_instance_parameter_overrides

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  tags = {
    Project   = "lesson-db-module"
    Owner     = "student"
    ManagedBy = "Terraform"
  }

  depends_on = [module.vpc]
}
