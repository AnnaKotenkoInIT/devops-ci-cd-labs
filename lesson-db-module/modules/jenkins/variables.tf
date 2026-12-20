variable "namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "release_name" {
  description = "Helm release name"
  type        = string
  default     = "jenkins"
}

variable "chart_version" {
  description = "Jenkins Helm chart version"
  type        = string
  default     = "5.15.18"
}

variable "storage_size" {
  description = "Persistent storage size for Jenkins"
  type        = string
  default     = "8Gi"
}


variable "github_token" {
  description = "GitHub token for Jenkins credentials"
  type        = string
  sensitive   = true
}
