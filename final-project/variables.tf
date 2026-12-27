variable "aws_region" {
  description = "AWS region for infrastructure resources."
  type        = string
  default     = "eu-north-1"
}

variable "database_name" {
  description = "Name prefix for project resources."
  type        = string
  default     = "final-project"
}

# VPC variables

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "CIDR blocks for public subnets."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_subnets" {
  description = "CIDR blocks for private subnets."
  type        = list(string)
  default     = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
}

variable "availability_zones" {
  description = "Availability Zones for the subnets."
  type        = list(string)
  default     = ["eu-north-1a", "eu-north-1b", "eu-north-1c"]
}

# ECR variables

variable "ecr_repository_name" {
  description = "Name of the ECR repository for the Django application."
  type        = string
  default     = "final-project-django"
}

# EKS variables

variable "cluster_version" {
  description = "Kubernetes version for EKS."
  type        = string
  default     = "1.37"
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes."
  type        = string
  default     = "t3.small"
}

variable "node_desired_size" {
  description = "Desired number of EKS worker nodes."
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum number of EKS worker nodes."
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum number of EKS worker nodes."
  type        = number
  default     = 3
}

variable "public_access_cidrs" {
  description = "Public IPv4 CIDRs allowed to access the EKS Kubernetes API."
  type        = list(string)

  validation {
    condition     = length(var.public_access_cidrs) > 0
    error_message = "At least one public access CIDR must be specified."
  }
}

# Database variables

variable "use_aurora" {
  description = "Set true to create Aurora; false to create standard RDS."
  type        = bool
  default     = false
}

variable "engine" {
  description = "Database engine. Use postgres/mysql for RDS or aurora-postgresql/aurora-mysql for Aurora."
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "Database engine version supported by the selected AWS region."
  type        = string
  default     = "16.16"
}

variable "instance_class" {
  description = "Database instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "multi_az" {
  description = "Enable Multi-AZ for standard RDS."
  type        = bool
  default     = false
}

variable "db_name" {
  description = "Initial database name."
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Database master username."
  type        = string
  default     = "dbadmin"
}

variable "db_password" {
  description = "Database master password."
  type        = string
  sensitive   = true
}

variable "allowed_cidr_blocks" {
  description = "Additional CIDR blocks allowed to access the database."
  type        = list(string)
  default     = []
}

variable "parameter_group_family" {
  description = "Standard RDS parameter group family."
  type        = string
  default     = ""
}

variable "aurora_cluster_parameter_group_family" {
  description = "Aurora cluster parameter group family."
  type        = string
  default     = ""
}

variable "aurora_instance_parameter_group_family" {
  description = "Aurora instance parameter group family."
  type        = string
  default     = ""
}

variable "parameter_overrides" {
  description = "Optional engine-specific database parameter overrides."
  type        = map(string)
  default     = {}
}

variable "deletion_protection" {
  description = "Enable database deletion protection."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot when deleting the database."
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "Database backup retention period in days."
  type        = number
  default     = 1
}

variable "aurora_cluster_parameter_overrides" {
  description = "Custom Aurora cluster-level parameter overrides."
  type        = map(string)
  default     = {}
}

variable "aurora_instance_parameter_overrides" {
  description = "Custom Aurora instance-level parameter overrides."
  type        = map(string)
  default     = {}
}
