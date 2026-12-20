# Example root configuration for the reusable RDS module.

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

  vpc_id              = var.vpc_id
  subnet_ids          = var.subnet_ids
  allowed_cidr_blocks = var.allowed_cidr_blocks

  parameter_group_family                 = var.parameter_group_family
  aurora_cluster_parameter_group_family  = var.aurora_cluster_parameter_group_family
  aurora_instance_parameter_group_family = var.aurora_instance_parameter_group_family
  parameter_overrides                    = var.parameter_overrides

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  tags = {
    Project = "lesson-db-module"
    Owner   = "student"
  }
}

