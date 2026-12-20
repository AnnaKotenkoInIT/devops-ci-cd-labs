variable "aws_region" {
  description = "AWS region for database resources."
  type        = string
  default     = "eu-north-1"
}

variable "database_name" {
  description = "Name prefix for database resources."
  type        = string
  default     = "lesson-db"
}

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
  default     = "16.4"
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
  description = "Database master password. Supply through a secure variable file or environment variable."
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "Existing VPC ID."
  type        = string
}

variable "subnet_ids" {
  description = "At least two private subnet IDs in different Availability Zones."
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access the database."
  type        = list(string)
  default     = []
}

variable "parameter_group_family" {
  description = "Standard RDS parameter group family, e.g. postgres16 or mysql8.0."
  type        = string
  default     = "postgres16"
}

variable "aurora_cluster_parameter_group_family" {
  description = "Aurora cluster parameter group family, e.g. aurora-postgresql16."
  type        = string
  default     = "aurora-postgresql16"
}

variable "aurora_instance_parameter_group_family" {
  description = "Aurora instance parameter group family."
  type        = string
  default     = "aurora-postgresql16"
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
  default     = 7
}
