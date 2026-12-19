# Lesson 8–9: Jenkins CI/CD and Argo CD GitOps

## Overview

This project demonstrates an automated CI/CD and GitOps workflow for a Django application deployed to Amazon EKS.

Infrastructure is provisioned using Terraform. Jenkins is installed using Helm and builds Docker images with Kaniko. Images are pushed to Amazon ECR. Jenkins then updates the image tag in a separate GitOps repository. Argo CD monitors that repository and synchronizes the Kubernetes application.

## Architecture

The workflow consists of:

1. Terraform provisions AWS infrastructure.
2. Amazon VPC provides public and private subnets.
3. Amazon EKS provides the Kubernetes cluster and worker nodes.
4. Amazon ECR stores Docker images.
5. Jenkins runs in Kubernetes and uses a Kubernetes agent.
6. Kaniko builds the Django Docker image and pushes it to ECR.
7. Jenkins updates `charts/django-app/values.yaml` in the GitOps repository.
8. Argo CD detects the Git change and deploys the updated Helm chart.

### Repositories

- Infrastructure and application source: https://github.com/AnnaKotenkoInIT/devops-ci-cd-labs
- GitOps repository: https://github.com/AnnaKotenkoInIT/devops-ci-cd-gitops

## Project structure

```text
lesson-8-9/
├── app/
│   ├── docker_django/
│   ├── Dockerfile
│   ├── manage.py
│   └── requirements.txt
├── bootstrap/
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   ├── eks/
│   ├── jenkins/
│   └── argo_cd/
├── charts/
│   └── django-app/
├── backend.tf
├── main.tf
├── outputs.tf
├── storage_class.tf
└── Jenkinsfile
```

## Technologies

- Terraform
- AWS VPC
- Amazon EKS
- Amazon ECR
- AWS IAM and EKS Pod Identity
- Kubernetes
- Helm
- Jenkins
- Kaniko
- Argo CD
- Django
- PostgreSQL
- GitHub

## AWS infrastructure

Terraform provisions:

- VPC with public and private subnets.
- Internet Gateway and NAT Gateway.
- Amazon EKS cluster and managed node group.
- Amazon ECR repository with image scanning enabled.
- IAM roles and policies for EKS, EBS CSI and Jenkins agents.
- EBS CSI driver and Kubernetes storage class.
- Jenkins installed through the Jenkins Helm chart.
- Argo CD installed through the Argo CD Helm chart.
- Metrics Server for Kubernetes autoscaling.

### Terraform backend

Terraform state is stored remotely in Amazon S3 with state locking.

- AWS region: `eu-north-1`
- S3 bucket: `annakotenko-devops-lesson-8-9-tfstate-215493805618`
- DynamoDB lock table: `lesson-8-9-terraform-locks`

## Deployment

Run the following commands from the `lesson-8-9` directory.

### 1. Initialize Terraform

```powershell
terraform init
```

### 2. Validate configuration

```powershell
terraform fmt -recursive
terraform validate
```

### 3. Create and review the execution plan

```powershell
terraform plan -out=tfplan
```

### 4. Deploy infrastructure

```powershell
terraform apply "tfplan"
```

Confirm the operation by entering `yes`.

### 5. Configure kubectl

```powershell
aws eks update-kubeconfig `
  --region eu-north-1 `
  --name lesson-8-9-eks `
  --profile admin
```

Verify cluster access:

```powershell
kubectl get nodes
kubectl get pods -A
```

## Django application

The Django application is packaged using the Dockerfile in `app/`.

The Helm chart is located in the GitOps repository:

```text
charts/django-app/
├── Chart.yaml
├── values.yaml
└── templates/
    ├── configmap.yaml
    ├── deployment.yaml
    ├── service.yaml
    ├── hpa.yaml
    ├── ingress.yaml
    ├── migration-job.yaml
    ├── postgres-deployment.yaml
    ├── postgres-service.yaml
    └── pvc.yaml
```

The chart configures:

- Django Deployment.
- Kubernetes Service.
- ConfigMap for application configuration.
- PostgreSQL Deployment and Service.
- PersistentVolumeClaim for PostgreSQL data.
- Database migration Job.
- Horizontal Pod Autoscaler.
- Optional Ingress.

The HPA is configured with a minimum of 2 replicas, a maximum of 6 replicas and a target CPU utilization of 70%.

Application secrets are provided through a Kubernetes Secret and are not stored in Git.

## Jenkins CI/CD pipeline

Jenkins is installed in the Kubernetes cluster using Helm.

The Jenkins controller uses Kubernetes agents to execute pipeline stages.

The pipeline is defined in `Jenkinsfile`.

### Pipeline stages

1. **Checkout** — retrieves the application source code.
2. **Build and Push Image** — uses Kaniko to build the Docker image and push it to Amazon ECR.
3. **Update GitOps Helm Values** — updates the image tag in the separate GitOps repository and pushes the change to its `main` branch.

### Jenkins configuration

Create a Jenkins credential with the following settings:

- Kind: Secret text
- ID: `github-token`
- Secret: GitHub Personal Access Token with write access to the GitOps repository.

Configure a Jenkins Pipeline job:

- Definition: Pipeline script from SCM
- SCM: Git
- Repository URL: `https://github.com/AnnaKotenkoInIT/devops-ci-cd-labs.git`
- Branch: `*/lesson-8-9`
- Script Path: `lesson-8-9/Jenkinsfile`

Run the pipeline and verify that the image is available in ECR and the GitOps repository contains the updated image tag.

## Argo CD GitOps deployment

Argo CD is installed through Terraform using the Helm provider.

The Argo CD Application is configured to monitor:

- Repository: `https://github.com/AnnaKotenkoInIT/devops-ci-cd-gitops.git`
- Branch: `main`
- Chart path: `charts/django-app`
- Destination namespace: `default`

Automated synchronization is enabled after the application prerequisites are configured.

Argo CD detects changes in the GitOps repository and synchronizes the Kubernetes resources.

## Verification

### Kubernetes

```powershell
kubectl get nodes
kubectl get pods -A
kubectl get deployments -n default
kubectl get services -n default
kubectl get hpa -n default
kubectl get pvc -n default
```

### Jenkins

Verify that the Jenkins pipeline completes successfully and that the Docker image is pushed to ECR.

### Amazon ECR

Verify that the repository contains the image tag produced by Jenkins.

### Argo CD

Verify that the Django application reaches:

- Sync status: `Synced`
- Health status: `Healthy`

### Application

Retrieve the external address:

```powershell
kubectl get service -n default
```

Open the external address of the Django Service in a browser to verify application availability.

## Screenshots

Add deployment screenshots to this section:

1. VPC and subnet configuration.
2. EKS cluster status.
3. EKS managed node group.
4. ECR repository and pushed Docker image.
5. Jenkins successful pipeline.
6. Argo CD application showing `Synced` and `Healthy`.
7. Django application running in Kubernetes.

## Cleanup

After completing verification and collecting screenshots, remove the Terraform-managed infrastructure:

```powershell
terraform destroy
```

Confirm the operation by entering `yes`.

The remote Terraform backend resources are managed separately and should only be removed after the Terraform state is no longer needed.

## Result

The project implements a CI/CD and GitOps workflow in which Jenkins builds and publishes Docker images to Amazon ECR, updates the image version in a separate Git repository, and Argo CD synchronizes the Kubernetes application from that repository.
