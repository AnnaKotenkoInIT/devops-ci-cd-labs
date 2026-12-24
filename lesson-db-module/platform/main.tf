resource "kubernetes_secret_v1" "django" {
  metadata {
    name      = "django-secrets"
    namespace = "default"
  }

  type = "Opaque"

  data = {
    POSTGRES_PASSWORD = var.db_password
    DJANGO_SECRET_KEY = var.django_secret_key
  }
}

module "jenkins" {
  source = "../modules/jenkins"

  github_token = var.github_token
  storage_size = var.jenkins_storage_size
}

module "argo_cd" {
  source = "../modules/argo_cd"

  git_repo_url          = "https://github.com/AnnaKotenkoInIT/devops-ci-cd-labs.git"
  target_revision       = "lesson-db-module"
  chart_path            = "charts/django-app"
  destination_namespace = "default"

  depends_on = [
    kubernetes_secret_v1.django
  ]
}
