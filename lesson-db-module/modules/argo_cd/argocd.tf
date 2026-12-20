resource "helm_release" "argocd" {
  name             = var.release_name
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [
    file("${path.module}/values.yaml")
  ]

  timeout = 900
  wait    = true
}

resource "helm_release" "argocd_apps" {
  name      = "argocd-apps"
  chart     = "${path.module}/charts"
  namespace = var.namespace

  values = [
    yamlencode({
      repository = {
        url      = var.git_repo_url
        name     = "django-gitops"
        username = ""
        password = ""
      }

      application = {
        name                 = "django-app"
        project              = "default"
        destinationServer    = "https://kubernetes.default.svc"
        destinationNamespace = var.destination_namespace

        source = {
          targetRevision = var.target_revision
          path           = var.chart_path
        }

        syncPolicy = {
          enabled = true
          automated = {
            prune    = true
            selfHeal = true
          }

          syncOptions = ["CreateNamespace=true"]
        }
      }
    })
  ]

  depends_on = [
    helm_release.argocd
  ]

  timeout = 300
  wait    = false
}



