# Lesson 7 — Kubernetes and Helm

## Project Overview

The goal of this assignment is to deploy a Django application to a Kubernetes cluster using Amazon EKS, Terraform, Docker, Amazon ECR, and Helm.

The project includes AWS infrastructure provisioning, Docker image management, and application deployment using a Helm chart.

## Technologies Used

- **Terraform** — Infrastructure as Code (IaC).
- **Amazon EKS** — Managed Kubernetes cluster.
- **Amazon ECR** — Docker image registry.
- **Docker** — Application containerization.
- **Kubernetes** — Container orchestration.
- **Helm** — Kubernetes package manager.
- **PostgreSQL 16** — Relational database.
- **AWS Load Balancer** — External application access.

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

- S3 bucket for remote Terraform state with versioning and encryption.
- S3 native state locking using `use_lockfile = true`.
- DynamoDB table provisioned by the backend module.
- VPC with CIDR block `10.0.0.0/16`.
- Three public and three private subnets across three Availability Zones.
- Internet Gateway.
- NAT Gateway for outbound internet access from private subnets.
- Amazon ECR repository with image scanning enabled.
- ECR lifecycle policy that keeps the latest 10 images.
- Amazon EKS cluster.
- EKS managed node group.

**AWS Region:** `eu-north-1` (Stockholm).

**EKS Cluster:** `lesson-7-eks`.

**ECR Repository:** `lesson-7-django`.

**Worker Node Instance Type:** `t3.small`.

### Network Architecture

The EKS control plane and worker nodes use private subnets.

Worker nodes do not receive public IP addresses. A NAT Gateway in a public subnet provides outbound internet access for private subnet resources.

For this educational project, one NAT Gateway is shared by the private subnets. This reduces infrastructure costs but does not provide multi-AZ NAT redundancy.

The EKS public API endpoint is restricted using `public_access_cidrs`. Update the configured CIDR to the trusted administrator's public IP before provisioning if necessary.

## Terraform Deployment

### Prerequisites

Install and configure:

- Terraform >= 1.5.0.
- AWS CLI.
- Docker.
- kubectl.
- Helm.
- AWS credentials with the required permissions and an AWS CLI profile named `admin`.

The configured AWS region is `eu-north-1`.

### Step 1. Bootstrap the Terraform backend

The S3 backend bucket is provisioned by the same Terraform configuration. Therefore, it must be created before Terraform can use it as a remote backend.

From the `lesson-7` directory, temporarily rename `backend.tf`:

```powershell
Rename-Item .\backend.tf backend.tf.disabled
```

Initialize Terraform with local state:

```powershell
terraform init
```

Create the backend resources first:

```powershell
terraform plan -target=module.s3_backend
terraform apply -target=module.s3_backend
```

After the S3 bucket and DynamoDB table have been created, restore the backend configuration:

```powershell
Rename-Item .\backend.tf.disabled backend.tf
```

Migrate the local Terraform state to the S3 backend:

```powershell
terraform init -migrate-state
```

The backend uses S3 native locking through `use_lockfile`. The DynamoDB table is provisioned by the module but is not used by the current backend locking configuration.

### Step 2. Provision AWS infrastructure

Review the Terraform execution plan:

```powershell
terraform plan
```

Apply the infrastructure configuration:

```powershell
terraform apply
```

Review the Terraform outputs:

```powershell
terraform output
```

The outputs include the VPC ID, subnet IDs, ECR repository URL, EKS cluster name, cluster endpoint, and node group name.

## Docker and Amazon ECR

The Django application from Lesson 4 is used to build the Docker image.

### Step 1. Authenticate to Amazon ECR

Get the AWS account ID and repository URL:

```powershell
$AWS_ACCOUNT_ID = aws sts get-caller-identity --profile admin --query Account --output text
$ECR_REGISTRY = "$AWS_ACCOUNT_ID.dkr.ecr.eu-north-1.amazonaws.com"
$ECR_REPOSITORY_URL = terraform output -raw ecr_repository_url
$IMAGE_TAG = "v1.0.0"
```

Authenticate Docker to Amazon ECR:

```powershell
aws ecr get-login-password --region eu-north-1 --profile admin | docker login --username AWS --password-stdin $ECR_REGISTRY
```

### Step 2. Build the Docker image

Run the following command from the `lesson-7` directory:

```powershell
docker build -t "lesson-7-django:$IMAGE_TAG" .\app
```

### Step 3. Tag and push the image

```powershell
docker tag "lesson-7-django:$IMAGE_TAG" "${ECR_REPOSITORY_URL}:$IMAGE_TAG"
```

```powershell
docker push "${ECR_REPOSITORY_URL}:$IMAGE_TAG"
```

The image reference used by the Helm chart is:

```text
215493805618.dkr.ecr.eu-north-1.amazonaws.com/lesson-7-django:v1.0.0
```

Use an immutable, versioned image tag instead of `latest` to make deployments more predictable.

## Kubernetes and Helm Deployment

### Step 1. Configure kubectl

Update the local kubeconfig to access the EKS cluster:

```powershell
aws eks update-kubeconfig --region eu-north-1 --name lesson-7-eks --profile admin
```

Check cluster access:

```powershell
kubectl get nodes
```

### Step 2. Create the Kubernetes Secret

The Helm chart references an existing Secret named `django-secrets`.

It contains two keys:

- `DJANGO_SECRET_KEY` — Django application secret key.
- `POSTGRES_PASSWORD` — PostgreSQL database password.

Create the Secret before installing the Helm chart:

```powershell
kubectl create secret generic django-secrets `
  --from-literal=DJANGO_SECRET_KEY="replace-with-a-long-random-secret" `
  --from-literal=POSTGRES_PASSWORD="replace-with-a-strong-password" `
  --dry-run=client -o yaml | kubectl apply -f -
```

Replace the example values with actual secure values before deployment.

Do not commit real credentials or Kubernetes Secret manifests containing real credentials to Git.

### Step 3. Validate the Helm chart

Run Helm lint:

```powershell
helm lint .\charts\django-app
```

Render the Kubernetes manifests locally:

```powershell
helm template django-app .\charts\django-app
```

### Step 4. Install or upgrade the application

```powershell
helm upgrade --install django-app .\charts\django-app
```

## Kubernetes Resources

The `django-app` Helm chart deploys the following resources:

- **Django Deployment** — Runs the Django application. Its replica count is managed by HPA.
- **PostgreSQL Deployment** — Runs PostgreSQL with one replica.
- **Service (LoadBalancer)** — Exposes Django externally.
- **Service (ClusterIP)** — Provides internal PostgreSQL access.
- **ConfigMap** — Stores non-sensitive application and database configuration.
- **Kubernetes Secret** — Stores Django and PostgreSQL credentials.
- **Horizontal Pod Autoscaler (HPA)** — Automatically scales Django replicas based on CPU utilization.

### Horizontal Pod Autoscaler

| Parameter | Value |
|---|---:|
| Minimum replicas | 2 |
| Maximum replicas | 6 |
| Target CPU utilization | 70% |

The HPA uses the Kubernetes `autoscaling/v2` API.

Metrics Server must be available in the cluster to provide resource metrics for HPA.

### PostgreSQL Configuration

PostgreSQL 16 runs as a separate Kubernetes Deployment.

Database connection settings are provided through ConfigMap and Secret resources.

For this educational lab, PostgreSQL uses an `emptyDir` volume for data storage.

**Important:** `emptyDir` is temporary storage. Database data may be lost when the Pod is deleted or recreated. A production deployment should use persistent storage, such as an AWS EBS-backed PersistentVolumeClaim, and configure backups.

## Verification

Check the Kubernetes nodes:

```powershell
kubectl get nodes
```

Check the application and database Pods:

```powershell
kubectl get pods
```

Check Deployments and Services:

```powershell
kubectl get deployments
kubectl get svc
```

Check HPA status:

```powershell
kubectl get hpa
```

Alternatively, retrieve the main resources together:

```powershell
kubectl get svc,hpa,pods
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

Get the external address:

```powershell
kubectl get svc django-app-django
```

Open the following URL after the LoadBalancer receives an external hostname:

```text
http://<AWS-LOADBALANCER-DNS>/admin/login/
```

## Verification Results

During the assignment deployment, the following components were successfully deployed and verified:

- Terraform-managed AWS infrastructure.
- Amazon EKS cluster.
- Two Kubernetes worker nodes in Ready state.
- Docker image stored in Amazon ECR.
- Django application deployment.
- PostgreSQL deployment.
- Successful Django database migrations.
- Helm chart deployment.
- Kubernetes ConfigMap and Secret.
- Metrics Server and HPA.
- AWS LoadBalancer with external application access.
- Successful HTTP response from the Django administration page (`HTTP 200 OK`).

The AWS infrastructure was subsequently destroyed to avoid ongoing charges. The deployment commands above document how to reproduce the environment.

## Security Considerations

- Sensitive values are not stored in Git.
- Kubernetes Secrets are used for application credentials.
- Terraform state is stored remotely in Amazon S3.
- S3 native state locking is enabled.
- EKS API public access is restricted by an IP allowlist.
- EKS worker nodes are placed in private subnets.
- ECR image scanning is enabled.
- ECR lifecycle policy limits retained images.
- Local credentials, Terraform state files, and environment files must be excluded from version control.

## Notes and Future Improvements

This project was created as a learning assignment.

For production use, additional configuration is required, including:

- HTTPS and TLS certificate management.
- A production-ready WSGI/ASGI server instead of Django's development server.
- Persistent PostgreSQL storage and backups.
- Django static file handling.
- High-availability NAT Gateway configuration.
- Secure secret management and rotation.
- Monitoring and centralized logging.

The chart includes optional Ingress-related configuration in `values.yaml`, but Ingress was not deployed as part of this implementation.
