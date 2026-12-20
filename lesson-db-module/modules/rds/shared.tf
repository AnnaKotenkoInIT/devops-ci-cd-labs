locals {
  db_port = var.port != 0 ? var.port : (
    contains(["postgres", "aurora-postgresql"], var.engine) ? 5432 : 3306
  )

  common_tags = merge(var.tags, {
    Name      = var.name
    ManagedBy = "Terraform"
  })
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
