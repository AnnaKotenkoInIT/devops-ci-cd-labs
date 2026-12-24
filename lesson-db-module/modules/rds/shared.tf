locals {
  db_port = var.port != 0 ? var.port : (
    contains(["postgres", "aurora-postgresql"], var.engine) ? 5432 : 3306
  )

  standard_parameter_group_family = var.parameter_group_family != "" ? var.parameter_group_family : (
    var.engine == "postgres"
    ? "postgres${split(".", var.engine_version)[0]}"
    : "mysql${join(".", slice(split(".", var.engine_version), 0, 2))}"
  )

  aurora_mysql_family = startswith(var.engine_version, "5.7.") ? "aurora-mysql5.7" : "aurora-mysql8.0"

  aurora_cluster_family = var.aurora_cluster_parameter_group_family != "" ? var.aurora_cluster_parameter_group_family : (
    var.engine == "aurora-postgresql"
    ? "aurora-postgresql${split(".", var.engine_version)[0]}"
    : local.aurora_mysql_family
  )

  aurora_instance_family = var.aurora_instance_parameter_group_family != "" ? var.aurora_instance_parameter_group_family : (
    var.engine == "aurora-postgresql"
    ? "aurora-postgresql${split(".", var.engine_version)[0]}"
    : local.aurora_mysql_family
  )

  common_tags = merge(var.tags, {
    Name      = var.name
    ManagedBy = "Terraform"
  })

  # Default parameters for standard RDS.
  standard_parameter_defaults = var.engine == "postgres" ? {
    max_connections = "100"
    log_statement   = "ddl"
    work_mem        = "4096"
    } : {
    max_connections = "100"
    slow_query_log  = "1"
    long_query_time = "2"
  }

  # Default parameters for Aurora cluster-level group.
  aurora_cluster_parameter_defaults = var.engine == "aurora-postgresql" ? {
    timezone        = "UTC"
    max_connections = "100"
    log_statement   = "ddl"
    } : {
    time_zone = "UTC"
  }

  # Default parameters for Aurora instance-level group.
  aurora_instance_parameter_defaults = var.engine == "aurora-postgresql" ? {
    work_mem = "4096"
    } : {
    max_connections = "100"
    slow_query_log  = "1"
    long_query_time = "2"
  }

  # Merge defaults with user-provided overrides.
  effective_standard_parameters = merge(
    local.standard_parameter_defaults,
    var.parameter_overrides
  )

  effective_aurora_cluster_parameters = merge(
    local.aurora_cluster_parameter_defaults,
    var.aurora_cluster_parameter_overrides
  )

  effective_aurora_instance_parameters = merge(
    local.aurora_instance_parameter_defaults,
    var.aurora_instance_parameter_overrides
  )
}

resource "aws_db_subnet_group" "this" {
  name        = "${var.name}-subnet-group"
  description = "Subnet group for ${var.name}"
  subnet_ids  = var.subnet_ids

  tags = local.common_tags
}

resource "aws_security_group" "this" {
  name        = "${var.name}-sg"
  description = "Database security group for ${var.name}"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = length(var.allowed_cidr_blocks) > 0 ? [1] : []

    content {
      description = "Database access"
      from_port   = local.db_port
      to_port     = local.db_port
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}
