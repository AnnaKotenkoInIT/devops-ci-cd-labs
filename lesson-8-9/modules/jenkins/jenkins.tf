resource "helm_release" "jenkins" {
  name             = var.release_name
  repository       = "https://charts.jenkins.io"
  chart            = "jenkins"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [
    templatefile("${path.module}/values.yaml", {
      storage_size = var.storage_size
      github_token = var.github_token
    })
  ]

  timeout = 900
  wait    = true
}
