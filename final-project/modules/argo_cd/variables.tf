variable "namespace" {
  description = "Kubernetes namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "release_name" {
  description = "Argo CD Helm release name"
  type        = string
  default     = "argocd"
}

variable "chart_version" {
  description = "Argo CD Helm chart version"
  type        = string
  default     = "9.4.3"
}

variable "git_repo_url" {
  description = "Git repository containing the Django Helm chart"
  type        = string
  default     = "https://github.com/AnnaKotenkoInIT/devops-ci-cd-labs.git"
}

variable "target_revision" {
  description = "Git branch tracked by Argo CD"
  type        = string
  default     = "final-project"
}

variable "chart_path" {
  description = "Path to the Django Helm chart in the Git repository"
  type        = string
  default     = "final-project/charts/django-app"
}

variable "destination_namespace" {
  description = "Kubernetes namespace where Django will be deployed"
  type        = string
  default     = "default"
}
