resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

resource "helm_release" "metrics_server" {
  name       = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  version    = "3.14.0"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name

  wait    = true
  timeout = 600

  values = [
    yamlencode({
      replicas = 1

      resources = {
        requests = {
          cpu    = "100m"
          memory = "200Mi"
        }
      }
    })
  ]
}

resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "prometheus"
  version    = "31.3.3"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name

  wait    = true
  timeout = 600

  values = [
    yamlencode({
      alertmanager = {
        enabled = false
      }

      "prometheus-node-exporter" = {
        enabled = false
      }

      "prometheus-pushgateway" = {
        enabled = false
      }

      "kube-state-metrics" = {
        enabled = true
      }

      server = {
        retention = "3d"

        resources = {
          requests = {
            cpu    = "200m"
            memory = "512Mi"
          }
          limits = {
            cpu    = "500m"
            memory = "768Mi"
          }
        }

        persistentVolume = {
          enabled      = true
          storageClass = "gp3"
          size         = "8Gi"
        }
      }
    })
  ]

  depends_on = [
    kubernetes_namespace_v1.monitoring,
    kubernetes_storage_class_v1.gp3
  ]
}

resource "helm_release" "grafana" {
  name       = "grafana"
  repository = "https://grafana-community.github.io/helm-charts"
  chart      = "grafana"
  version    = "15.7.0"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name

  wait    = true
  timeout = 600

  values = [
    yamlencode({
      service = {
        enabled = true
        type    = "ClusterIP"
        port    = 80
      }

      resources = {
        requests = {
          cpu    = "150m"
          memory = "256Mi"
        }
        limits = {
          cpu    = "500m"
          memory = "512Mi"
        }
      }

      persistence = {
        type             = "pvc"
        enabled          = true
        storageClassName = "gp3"
        size             = "2Gi"
      }

      datasources = {
        "datasources.yaml" = {
          apiVersion = 1

          datasources = [
            {
              name      = "Prometheus"
              type      = "prometheus"
              access    = "proxy"
              url       = "http://prometheus-server.monitoring.svc.cluster.local"
              isDefault = true
            }
          ]
        }
      }
    })
  ]

  depends_on = [
    helm_release.prometheus,
    kubernetes_storage_class_v1.gp3
  ]
}

