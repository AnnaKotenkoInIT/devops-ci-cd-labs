variable "aws_region" {
  description = "AWS region where the EKS cluster is deployed"
  type        = string
  default     = "eu-north-1"
}

variable "cluster_name" {
  description = "Name of the existing EKS cluster"
  type        = string
  default     = "final-project-eks"
}

variable "github_token" {
  description = "GitHub personal access token used by Jenkins"
  type        = string
  sensitive   = true
}

variable "jenkins_storage_size" {
  description = "Persistent storage size for Jenkins"
  type        = string
  default     = "8Gi"
}

variable "db_password" {
  description = "Password for the RDS database user"
  type        = string
  sensitive   = true
}

variable "django_secret_key" {
  description = "Secret key used by Django"
  type        = string
  sensitive   = true
}
