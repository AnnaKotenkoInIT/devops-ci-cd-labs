output "database_type" {
  description = "Selected database type."
  value       = var.use_aurora ? "aurora" : "rds"
}

output "endpoint" {
  description = "Database endpoint."
  value = var.use_aurora ? (
    try(aws_rds_cluster.this[0].endpoint, null)
    ) : (
    try(aws_db_instance.this[0].address, null)
  )
}

output "port" {
  description = "Database port."
  value       = local.db_port
}

output "database_name" {
  description = "Initial database name."
  value       = var.db_name
}

output "security_group_id" {
  description = "Database security group ID."
  value       = aws_security_group.this.id
}

output "subnet_group_name" {
  description = "Database subnet group name."
  value       = aws_db_subnet_group.this.name
}

output "rds_instance_id" {
  description = "Standard RDS instance identifier, or null when Aurora is selected."
  value       = try(aws_db_instance.this[0].id, null)
}

output "aurora_cluster_id" {
  description = "Aurora cluster identifier, or null when standard RDS is selected."
  value       = try(aws_rds_cluster.this[0].id, null)
}

output "aurora_writer_id" {
  description = "Aurora writer instance identifier, or null when standard RDS is selected."
  value       = try(aws_rds_cluster_instance.writer[0].id, null)
}
