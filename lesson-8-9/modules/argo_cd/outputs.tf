output "release_name" {
  description = "Argo CD Helm release name"
  value       = helm_release.argocd.name
}

output "namespace" {
  description = "Argo CD Kubernetes namespace"
  value       = helm_release.argocd.namespace
}

output "status" {
  description = "Argo CD Helm release status"
  value       = helm_release.argocd.status
}

output "server_service_name" {
  description = "Argo CD server Kubernetes service name"
  value       = "${var.release_name}-server"
}
