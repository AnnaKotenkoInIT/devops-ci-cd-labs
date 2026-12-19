terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region  = "eu-north-1"
  profile = "admin"
}

locals {
  project_name     = "lesson-8-9"
  eks_cluster_name = "${local.project_name}-eks"

  availability_zones = [
    "eu-north-1a",
    "eu-north-1b",
    "eu-north-1c"
  ]

  public_subnets = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]

  private_subnets = [
    "10.0.4.0/24",
    "10.0.5.0/24",
    "10.0.6.0/24"
  ]
}

module "vpc" {
  source = "./modules/vpc"

  vpc_name           = "${local.project_name}-vpc"
  vpc_cidr_block     = "10.0.0.0/16"
  availability_zones = local.availability_zones
  public_subnets     = local.public_subnets
  private_subnets    = local.private_subnets
  eks_cluster_name   = local.eks_cluster_name
}

module "ecr" {
  source = "./modules/ecr"

  ecr_name     = "${local.project_name}-django"
  scan_on_push = true
}

module "eks" {
  source = "./modules/eks"

  cluster_name       = local.eks_cluster_name
  ecr_repository_arn = module.ecr.repository_arn
  cluster_version    = "1.37"
  private_subnet_ids = module.vpc.private_subnet_ids

  node_instance_type = "t3.small"
  node_desired_size  = 2
  node_min_size      = 2
  node_max_size      = 3

  public_access_cidrs = [
    "91.210.248.217/32"
  ]
}

module "s3_backend" {
  source = "./modules/s3-backend"

  bucket_name = "annakotenko-devops-lesson-8-9-tfstate-215493805618"
  table_name  = "lesson-8-9-terraform-locks"
}




# Helm provider for deploying applications to EKS
provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args = [
        "eks",
        "get-token",
        "--cluster-name", module.eks.cluster_name,
        "--region", "eu-north-1",
        "--profile", "admin"
      ]
    }
  }
}

# Kubernetes provider for managing EKS resources
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name", module.eks.cluster_name,
      "--region", "eu-north-1",
      "--profile", "admin"
    ]
  }
}

# Jenkins CI server
module "jenkins" {
  source = "./modules/jenkins"

  providers = {
    helm = helm
  }

  depends_on = [module.eks, kubernetes_storage_class_v1.gp3]
}

# Argo CD GitOps controller
module "argo_cd" {
  source = "./modules/argo_cd"

  providers = {
    helm = helm
  }

  git_repo_url          = "https://github.com/AnnaKotenkoInIT/devops-ci-cd-gitops.git"
  target_revision       = "main"
  chart_path            = "charts/django-app"
  destination_namespace = "default"

  depends_on = [module.eks]
}




# Kubernetes Metrics Server for HPA
resource "helm_release" "metrics_server" {
  name       = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  version    = "3.14.0"
  namespace  = "kube-system"

  values = [
    yamlencode({
      replicas = 1
      apiService = {
        create = true
      }
      resources = {
        requests = {
          cpu    = "100m"
          memory = "200Mi"
        }
      }
    })
  ]

  timeout = 600
  wait    = true

  depends_on = [module.eks]
}







