# DevOps Final Project — AWS, Terraform, Kubernetes and CI/CD

## 1. Project Overview

This project demonstrates an end-to-end DevOps workflow using AWS, Terraform, Amazon EKS, Docker, Jenkins, Argo CD, Prometheus, and Grafana.

The infrastructure is provisioned using Terraform. A Django application is containerized with Docker, built and pushed to Amazon ECR by Jenkins, and deployed to Amazon EKS using Argo CD and Helm.

Prometheus collects Kubernetes metrics, while Grafana provides dashboards for monitoring application and cluster health.

## 2. Architecture

The project includes the following components:

- **Amazon VPC** — isolated network with public and private subnets.
- **Amazon EKS** — managed Kubernetes cluster.
- **Amazon RDS** — managed PostgreSQL database.
- **Amazon ECR** — private Docker image repository.
- **Jenkins** — CI pipeline for building and publishing Docker images.
- **Argo CD** — GitOps continuous delivery.
- **Helm** — Kubernetes application packaging and deployment.
- **Prometheus** — metrics collection.
- **Grafana** — monitoring dashboards.
- **Metrics Server and HPA** — resource metrics and application autoscaling.
- **Terraform** — infrastructure as code.

### Application deployment flow

1. Jenkins retrieves the application source code from GitHub.
2. Jenkins builds the Django Docker image.
3. Jenkins authenticates to Amazon ECR and pushes the image.
4. Jenkins updates the application image tag in the GitOps repository.
5. Argo CD detects the Git change and synchronizes the application.
6. Kubernetes runs the Django application using the configured Helm chart.
7. Prometheus collects monitoring metrics.
8. Grafana visualizes the collected metrics.

## 3. Repository Structure

```text
final-project/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── backend.tf
├── bootstrap/
├── platform/
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   └── monitoring.tf
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   ├── eks/
│   ├── rds/
│   ├── jenkins/
│   └── argo_cd/
├── charts/
│   └── django-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
├── app/
│   ├── Dockerfile
│   ├── manage.py
│   ├── requirements.txt
│   └── docker_django/
├── Jenkinsfile
└── README.md
```

## 4. Prerequisites

Install and configure:

- AWS CLI
- Terraform
- kubectl
- Helm
- Docker Desktop
- Git

Configure AWS CLI credentials and select the required AWS profile.

The project uses the following AWS configuration:

- AWS Region: `eu-north-1`
- AWS CLI Profile: `admin`
- EKS Cluster: `final-project-eks`
- ECR Repository: `final-project-django`

Do not commit credentials, passwords, access tokens, private keys, or `.tfvars` files containing secrets.

## 5. Terraform Infrastructure Deployment

### Step 1. Initialize the Terraform backend

The project uses an S3 bucket for Terraform state storage and a DynamoDB table for state locking.

The backend resources are managed through the `bootstrap` directory.

For a new environment, create the backend resources first:

```powershell
cd bootstrap
terraform init
terraform validate
terraform plan
terraform apply
```

The existing project backend uses:

- S3 bucket: `final-project-terraform-state-215493805618`
- DynamoDB table: `final-project-terraform-locks`

If the backend already exists, do not recreate or delete it unnecessarily.

### Step 2. Deploy AWS infrastructure

Return to the project root:

```powershell
cd ..
terraform init
terraform validate
terraform plan
terraform apply
```

Terraform provisions the AWS infrastructure, including:

- VPC and networking resources
- EKS cluster and worker nodes
- ECR repository
- RDS PostgreSQL database
- IAM permissions and security resources

### Step 3. Configure the Kubernetes platform

Initialize and deploy the platform components:

```powershell
cd platform
terraform init
terraform validate
terraform plan
terraform apply
```

The platform configuration installs Jenkins, Argo CD, monitoring components, Kubernetes secrets, and the required storage configuration.

Sensitive values must be supplied through the configured Terraform variables and must not be committed to Git.

## 6. Connect kubectl to Amazon EKS

Configure the Kubernetes context:

```powershell
aws eks update-kubeconfig --region eu-north-1 --name final-project-eks --profile admin
```

Verify the cluster:

```powershell
kubectl get nodes
kubectl cluster-info
```

## 7. Jenkins CI Pipeline

Jenkins is deployed in the `jenkins` namespace.

The Jenkins pipeline automates the application build and image publishing process.

The pipeline performs the following tasks:

1. Checks out the source code.
2. Builds the Django Docker image.
3. Authenticates to Amazon ECR.
4. Pushes the image to the ECR repository.
5. Updates the GitOps application image tag.

The application image is stored in:

```text
215493805618.dkr.ecr.eu-north-1.amazonaws.com/final-project-django
```

### Access Jenkins

Run:

```powershell
kubectl port-forward svc/jenkins 8080:8080 -n jenkins
```

Open:

```text
http://localhost:8080
```

Check Jenkins workloads:

```powershell
kubectl get all -n jenkins
```

## 8. Argo CD GitOps Deployment

Argo CD monitors the GitHub repository and automatically synchronizes the Kubernetes application configuration.

Application configuration:

- Repository: `https://github.com/AnnaKotenkoInIT/devops-ci-cd-labs.git`
- Branch: `final-project`
- Helm chart path: `final-project/charts/django-app`
- Destination namespace: `default`

Automated synchronization is configured with pruning and self-healing.

### Access Argo CD

Run:

```powershell
kubectl port-forward svc/argocd-server 8081:443 -n argocd
```

Open:

```text
https://localhost:8081
```

Check Argo CD resources:

```powershell
kubectl get all -n argocd
```

The application should report:

- Sync Status: `Synced`
- Health Status: `Healthy`

## 9. Django Application

The Django application is packaged into a Docker image and deployed to Amazon EKS using the `django-app` Helm chart.

The application uses Amazon RDS PostgreSQL as its database.

Kubernetes resources include:

- Deployment
- Service of type LoadBalancer
- ConfigMap
- Kubernetes Secret
- Horizontal Pod Autoscaler

Check the application:

```powershell
kubectl get all -n default
kubectl get pods -n default -o wide
kubectl get hpa -n default
```

The Django administration interface is available at:

```text
http://<LOAD_BALANCER_DNS>/admin/
```

## 10. Monitoring with Prometheus and Grafana

Prometheus collects Kubernetes metrics and Grafana provides a visual monitoring dashboard.

Monitoring components are deployed in the `monitoring` namespace.

The Grafana Prometheus data source uses:

```text
http://prometheus-server.monitoring.svc.cluster.local
```

### Access Grafana

Run:

```powershell
kubectl port-forward svc/grafana 3000:80 -n monitoring
```

Open:

```text
http://localhost:3000
```

The Grafana dashboard includes panels for:

- Ready application Pods
- Container restarts
- CPU usage
- Application Pod memory usage

The Prometheus query below can be used to verify monitoring targets:

```promql
up
```

A value of `1` indicates that the corresponding target is being scraped successfully.

Another useful query checks ready Pods:

```promql
sum(kube_pod_status_ready{namespace="default", condition="true"})
```

### Check monitoring resources

```powershell
kubectl get all -n monitoring
kubectl top nodes
kubectl top pods -A
```

## 11. Autoscaling

The project uses Kubernetes Horizontal Pod Autoscaler (HPA) to scale the Django application based on CPU utilization.

The configured HPA parameters are:

- Minimum replicas: 2
- Maximum replicas: 6
- Target CPU utilization: 70%

Check autoscaling:

```powershell
kubectl get hpa -n default
```

Check node and Pod metrics:

```powershell
kubectl top nodes
kubectl top pods -A
```

## 12. Validation

The following commands can be used to verify the deployed environment:

```powershell
kubectl get nodes

kubectl get all -n jenkins
kubectl get all -n argocd
kubectl get all -n monitoring
kubectl get all -n default

kubectl get hpa -n default
kubectl get pvc -A

kubectl top nodes
kubectl top pods -A
```

Expected results:

- EKS worker nodes are `Ready`.
- Jenkins workloads are running.
- Argo CD is running and the application is `Synced` and `Healthy`.
- Django application Pods are running.
- Prometheus and Grafana are running.
- Monitoring metrics are available.
- HPA is configured for the Django application.

## 13. AWS Cost Management and Cleanup

AWS resources may incur charges while running.

After completing validation and collecting the required screenshots, destroy the infrastructure using Terraform.

Destroy the platform resources first:

```powershell
cd platform
terraform destroy
```

Then destroy the root infrastructure:

```powershell
cd ..
terraform destroy
```

The backend resources must be handled separately and only after the Terraform states are no longer needed.

**Important:** Destroying the S3 backend bucket and DynamoDB lock table removes the remote Terraform state infrastructure. Do not delete the backend before completing all Terraform cleanup operations.

For a future deployment, recreate the backend first, then initialize and deploy the root infrastructure, followed by the platform components.

## 14. Project Delivery

GitHub repository:

https://github.com/AnnaKotenkoInIT/devops-ci-cd-labs

Deployment branch:

`final-project`

The final submission includes:

- GitHub repository link
- Project source code
- Terraform infrastructure modules
- Django application and Dockerfile
- Jenkins pipeline
- Argo CD and Helm configuration
- Prometheus and Grafana configuration
- Screenshots demonstrating successful deployment and monitoring

ZIP archive naming format:

`final_DevOps_Anna_Kotenko.zip`

---

**Project result:** An AWS-based DevOps environment provisioned with Terraform, with a Django application deployed to Amazon EKS through a Jenkins CI and Argo CD GitOps workflow, and monitored using Prometheus and Grafana.
