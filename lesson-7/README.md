# Lesson 7 — Kubernetes and Helm

## Project Overview

The goal of this assignment is to deploy a Django application to a Kubernetes cluster using Amazon EKS, Terraform, Docker, and Helm.

The project includes AWS infrastructure provisioning, Docker image management with Amazon ECR, and application deployment using Helm charts.

## Technologies Used

- **Terraform** — Infrastructure as Code (IaC).
- **Amazon EKS** — Managed Kubernetes cluster.
- **Amazon ECR** — Docker image registry.
- **Docker** — Application containerization.
- **Kubernetes** — Container orchestration.
- **Helm** — Kubernetes package manager.
- **PostgreSQL 16** — Relational database.
- **AWS LoadBalancer** — External application access.

## Project Structure

```text
lesson-7/
├── main.tf
├── backend.tf
├── outputs.tf
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   └── eks/
├── app/
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── manage.py
│   ├── requirements.txt
│   └── docker_django/
└── charts/
    └── django-app/
        ├── Chart.yaml
        ├── values.yaml
        └── templates/
            ├── deployment.yaml
            ├── service.yaml
            ├── configmap.yaml
            ├── hpa.yaml
            ├── postgres-deployment.yaml
            └── postgres-service.yaml
```

## AWS Infrastructure

Terraform provisions the following AWS resources:

- S3 bucket for Terraform remote state.
- DynamoDB table for Terraform state locking.
- VPC with CIDR block `10.0.0.0/16`.
- Public and private subnets across three Availability Zones.
- Internet Gateway and routing configuration.
- Amazon ECR repository.
- Amazon EKS cluster.
- EKS managed node group with two worker nodes.

**AWS Region:** `eu-north-1` (Stockholm).

**EKS Cluster:** `lesson-7-eks`.

**ECR Repository:** `lesson-7-django`.

**Worker Node Instance Type:** `t3.small`.

## Docker and Amazon ECR

The Django application from Lesson 4 was used to build a Docker image.

The image was pushed to Amazon ECR:

```text
215493805618.dkr.ecr.eu-north-1.amazonaws.com/lesson-7-django:latest
```

The EKS worker nodes successfully pull the image from the ECR repository.

## Kubernetes and Helm Deployment

The `django-app` Helm chart is used to deploy Django and PostgreSQL to the Kubernetes cluster.

The following Kubernetes resources are configured:

- **Deployment** — Django application with two replicas.
- **Deployment** — PostgreSQL with one replica.
- **Service (LoadBalancer)** — Exposes Django externally.
- **Service (ClusterIP)** — Provides internal PostgreSQL access.
- **ConfigMap** — Stores application and database configuration.
- **Secret** — Stores Django secret key and PostgreSQL password.
- **Horizontal Pod Autoscaler (HPA)** — Automatically scales Django replicas.

### Horizontal Pod Autoscaler

| Parameter              | Value |
| ---------------------- | ----: |
| Minimum replicas       |     2 |
| Maximum replicas       |     6 |
| Target CPU utilization |   70% |

Metrics Server is installed to provide resource metrics for HPA.

## PostgreSQL Configuration

PostgreSQL 16 runs as a separate Kubernetes Deployment.

Database connection settings are provided through ConfigMap and Secret resources.

For this lab environment, PostgreSQL uses an `emptyDir` volume for data storage. Database data is temporary and may be lost when the Pod is deleted.

## Deployment and Verification

Validate the Helm chart:

```powershell
helm lint .\charts\django-app
```

Render Kubernetes manifests:

```powershell
helm template django-app .\charts\django-app
```

Install or upgrade the application:

```powershell
helm upgrade --install django-app .\charts\django-app
```

Check Kubernetes resources:

```powershell
kubectl get nodes
kubectl get pods
kubectl get deployments
kubectl get svc
kubectl get hpa
```

Check resource metrics:

```powershell
kubectl top nodes
kubectl top pods
```

Apply Django database migrations:

```powershell
kubectl exec deployment/django-app-django -- python manage.py migrate
```

## Application Access

The Django administration login page is exposed through an AWS LoadBalancer.

**Application URL:**

```text
http://<AWS-LOADBALANCER-DNS>/admin/login/
```

The external HTTP request was successfully verified and returned:

```text
HTTP 200 OK
```

## Verification Results

The following components were successfully deployed and verified:

- Terraform-managed AWS infrastructure.
- Active Amazon EKS cluster.
- Two Kubernetes worker nodes in Ready state.
- Docker image stored in Amazon ECR.
- Django application running with two replicas.
- PostgreSQL running in Kubernetes.
- Successful Django database migrations.
- Helm chart deployment.
- Kubernetes ConfigMap and Secret.
- Metrics Server and HPA.
- AWS LoadBalancer with external application access.
- Successful HTTP response from the Django administration page.

## Security Considerations

- Sensitive values are not stored in Git.
- Kubernetes Secrets are used for application credentials.
- Terraform state is stored remotely in Amazon S3.
- Local credentials, Terraform state files, and environment files must be excluded from version control.

## Notes

This project was created as a learning assignment.

For production use, additional configuration is required, including HTTPS, a production-ready WSGI/ASGI server, persistent database storage, backups, and Django static file handling.

Ingress was not deployed as part of this implementation.
