output "database_type" {
  description = "Selected database type."
  value       = module.rds.database_type
}

output "database_endpoint" {
  description = "Database endpoint."
  value       = module.rds.endpoint
}

output "database_port" {
  description = "Database port."
  value       = module.rds.port
}

output "database_security_group_id" {
  description = "Database security group ID."
  value       = module.rds.security_group_id
}

output "rds_instance_id" {
  description = "Standard RDS instance ID, or null for Aurora."
  value       = module.rds.rds_instance_id
}

output "aurora_cluster_id" {
  description = "Aurora cluster ID, or null for standard RDS."
  value       = module.rds.aurora_cluster_id
}
