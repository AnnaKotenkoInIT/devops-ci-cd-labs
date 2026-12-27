# ECR outputs

output "ecr_repository_url" {
  description = "URL of the Django ECR repository."
  value       = module.ecr.repository_url
}

output "ecr_repository_name" {
  description = "Name of the Django ECR repository."
  value       = module.ecr.repository_name
}

# EKS outputs

output "eks_cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Kubernetes API endpoint."
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_certificate_authority_data" {
  description = "Base64 encoded EKS certificate authority data."
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

# RDS outputs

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
