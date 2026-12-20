output "release_name" {
  description = "Jenkins Helm release name"
  value       = helm_release.jenkins.name
}

output "namespace" {
  description = "Jenkins Kubernetes namespace"
  value       = helm_release.jenkins.namespace
}

output "service_name" {
  description = "Jenkins Kubernetes service name"
  value       = "${helm_release.jenkins.name}:8080"
}

output "admin_secret_name" {
  description = "Kubernetes Secret containing Jenkins admin credentials"
  value       = "${var.release_name}-secret"
}

