variable "name" {
  description = "Name prefix for database resources."
  type        = string
  default     = "app-db"
}

variable "use_aurora" {
  description = "Whether to create an Aurora cluster instead of a standard RDS instance."
  type        = bool
  default     = false
}

variable "engine" {
  description = "Database engine: postgres or mysql for RDS; aurora-postgresql or aurora-mysql for Aurora."
  type        = string
  default     = "postgres"

  validation {
    condition = var.use_aurora ? contains(
      ["aurora-postgresql", "aurora-mysql"], var.engine
    ) : contains(["postgres", "mysql"], var.engine)
    error_message = "For Aurora use aurora-postgresql or aurora-mysql. For standard RDS use postgres or mysql."
  }
}

variable "engine_version" {
  description = "Database engine version."
  type        = string
  default     = "16"
}

variable "instance_class" {
  description = "Database instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment for standard RDS. Aurora manages availability at cluster level."
  type        = bool
  default     = false
}

variable "db_name" {
  description = "Initial database name."
  type        = string
  default     = "appdb"
}

variable "username" {
  description = "Master database username."
  type        = string
  default     = "dbadmin"
}

variable "password" {
  description = "Master database password."
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPC ID where database resources will be created."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the database subnet group. Provide subnets in at least two Availability Zones."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "At least two subnet IDs must be provided."
  }
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to connect to the database."
  type        = list(string)
  default     = []
}

variable "port" {
  description = "Database port. Defaults to PostgreSQL or MySQL port based on engine."
  type        = number
  default     = 0
}

variable "allocated_storage" {
  description = "Allocated storage in GB for standard RDS."
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum autoscaled storage in GB for standard RDS."
  type        = number
  default     = 100
}

variable "storage_type" {
  description = "Storage type for standard RDS."
  type        = string
  default     = "gp3"
}

variable "parameter_group_family" {
  description = "Parameter group family for standard RDS, e.g. postgres16 or mysql8.0."
  type        = string
  default     = ""
}

variable "aurora_cluster_parameter_group_family" {
  description = "Aurora cluster parameter group family, e.g. aurora-postgresql16 or aurora-mysql8.0."
  type        = string
  default     = ""
}

variable "aurora_instance_parameter_group_family" {
  description = "Aurora instance parameter group family."
  type        = string
  default     = ""
}

variable "parameter_overrides" {
  description = "Custom database parameters. Parameter names and values depend on the selected engine."
  type        = map(string)
  default     = {}
}

variable "backup_retention_period" {
  description = "Database backup retention period in days for RDS and Aurora."
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Enable deletion protection."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot when deleting a database."
  type        = bool
  default     = true
}

variable "apply_immediately" {
  description = "Apply database modifications immediately."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to database resources."
  type        = map(string)
  default     = {}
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

