# Flexible Terraform Database Module and DevOps Platform

## Overview

This project demonstrates a reusable Terraform module for provisioning AWS relational databases and integrating database infrastructure into a DevOps platform.

The reusable RDS module supports two deployment modes:

| Configuration | Resources |
|---|---|
| `use_aurora = false` | Standard Amazon RDS DB instance |
| `use_aurora = true` | Amazon Aurora cluster and writer instance |

Supported database engines:

- PostgreSQL
- MySQL
- Aurora PostgreSQL
- Aurora MySQL

The repository also contains infrastructure modules and application deployment configuration for AWS, Kubernetes, Jenkins, and Argo CD.

## Architecture

The project is organized into two Terraform roots.

### Infrastructure root

The repository root provisions:

- VPC with public and private subnets.
- Amazon ECR repository.
- Amazon EKS cluster and managed node group.
- EBS CSI driver and Pod Identity configuration.
- Standard RDS or Aurora database.

### Platform root

The `platform/` directory configures services on an existing EKS cluster:

- Kubernetes StorageClass for gp3 volumes.
- Jenkins.
- Argo CD.
- Kubernetes Secret containing Django and database credentials.

The platform configuration is separated from the infrastructure root because the EKS cluster must exist before Kubernetes and Helm providers can connect to it.

### Application delivery

Jenkins builds the Django application into a container image and pushes it to Amazon ECR.

Jenkins updates the image tag in the Helm chart values file and commits the change to the GitOps branch.

Argo CD monitors the repository and synchronizes the Django application to Kubernetes.

## Project Structure

```text
lesson-db-module/
├── app/
│   ├── Dockerfile
│   ├── manage.py
│   ├── requirements.txt
│   └── docker_django/
├── bootstrap/
│   └── Optional remote-state bootstrap configuration
├── charts/
│   └── django-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
├── modules/
│   ├── argo_cd/
│   ├── ecr/
│   ├── eks/
│   ├── jenkins/
│   ├── rds/
│   ├── s3-backend/
│   └── vpc/
├── platform/
│   ├── main.tf
│   ├── providers.tf
│   ├── storage_class.tf
│   ├── variables.tf
│   └── versions.tf
├── Jenkinsfile
├── backend.tf
├── main.tf
├── outputs.tf
├── variables.tf
├── versions.tf
├── README.md
└── .gitignore
```

## Requirements

- Terraform >= 1.9.0
- AWS provider ~> 5.0
- Kubernetes provider ~> 3.0 for the platform root
- Helm provider ~> 3.0 for the platform root
- AWS CLI configured with the `admin` profile
- Docker-compatible container build environment
- kubectl and Helm for Kubernetes inspection and chart validation

AWS credentials and permissions are required to deploy the infrastructure.

## Reusable RDS Module

The reusable database module is located in `modules/rds/`.

| File | Responsibility |
|---|---|
| `variables.tf` | Module inputs and validation |
| `shared.tf` | DB Subnet Group, Security Group, shared locals and parameter defaults |
| `rds.tf` | Standard RDS instance and parameter group |
| `aurora.tf` | Aurora cluster, writer instance and parameter groups |
| `outputs.tf` | Database outputs |

Conditional resource creation uses Terraform's `count` argument.

- `use_aurora = false` creates standard RDS resources.
- `use_aurora = true` creates Aurora resources.
- Shared networking resources are created in both modes.

The module accepts an existing VPC ID and private subnet IDs. In this repository, the root configuration creates the VPC and passes its outputs to the RDS module.

### Standard RDS PostgreSQL

```hcl
use_aurora     = false
engine         = "postgres"
engine_version = "16.4"
instance_class = "db.t3.micro"
multi_az       = false
```

### Aurora PostgreSQL

```hcl
use_aurora     = true
engine         = "aurora-postgresql"
engine_version = "16.4"
instance_class = "db.t3.medium"
```

### Standard RDS MySQL

```hcl
use_aurora     = false
engine         = "mysql"
engine_version = "8.0.39"
instance_class = "db.t3.micro"
```

### Aurora MySQL

```hcl
use_aurora     = true
engine         = "aurora-mysql"
engine_version = "8.0.mysql_aurora.3.x"
instance_class = "db.t3.medium"
```

The engine version, instance class, and parameter group family must be compatible and supported in the selected AWS region.

For Aurora, the `engine` variable must be set to `aurora-postgresql` or `aurora-mysql`. Changing only `use_aurora` is not sufficient.

## Database Networking

The RDS module creates:

- DB Subnet Group using the supplied private subnet IDs.
- Security Group for database access.

At least two subnet IDs must be provided.

The root configuration allows connections from the private VPC subnet CIDR blocks. Additional CIDR blocks can be configured through `allowed_cidr_blocks`.

The database is not exposed publicly by this configuration.

## Database Parameters

The module supports separate parameter configuration for:

- Standard RDS parameter groups.
- Aurora cluster parameter groups.
- Aurora instance parameter groups.

Default parameter families are derived from the selected engine and engine version when explicit family variables are not provided.

Custom parameter values can be supplied through:

- `parameter_overrides`
- `aurora_cluster_parameter_overrides`
- `aurora_instance_parameter_overrides`

Parameter names and values must be supported by the selected engine and parameter group family.

## Root Infrastructure Configuration

The root `main.tf` creates and connects the infrastructure modules:

1. VPC.
2. ECR.
3. EKS.
4. RDS or Aurora.

The RDS module receives the VPC ID and private subnet IDs from the VPC module.

The EKS module receives the private subnet IDs and ECR repository ARN.

The root outputs include ECR repository information, EKS cluster information, and database connection information.

## Kubernetes Platform Configuration

The `platform/` directory is a separate Terraform root.

It connects to an existing EKS cluster using AWS credentials and configures Kubernetes and Helm providers.

It deploys:

- gp3 StorageClass.
- Jenkins.
- Argo CD.
- Django Kubernetes Secret.

The platform root expects the EKS cluster to have already been provisioned.

The database password and Django secret key are supplied as sensitive Terraform variables. Do not store their real values in Git.

## CI/CD Pipeline

The root `Jenkinsfile` defines the application delivery pipeline.

The pipeline:

1. Checks out the Git repository.
2. Builds the Django container image using Kaniko.
3. Authenticates to Amazon ECR using the Jenkins agent's AWS permissions.
4. Pushes the image to ECR.
5. Updates the image tag in `charts/django-app/values.yaml`.
6. Commits and pushes the GitOps change.

The commit message contains `[skip ci]` to prevent the image update from triggering another build.

The Jenkins agent uses the `jenkins-agent` Kubernetes ServiceAccount configured with EKS Pod Identity.

## GitOps Deployment

Argo CD monitors the Git repository and the `lesson-db-module` branch.

The application chart is located at:

```text
charts/django-app
```

Argo CD automatically synchronizes changes and enables pruning and self-healing.

The Django Helm chart uses the external RDS database. The in-cluster PostgreSQL deployment is disabled by default.

Before deploying the application, configure the actual RDS endpoint in:

```text
charts/django-app/values.yaml
```

Replace the placeholder `POSTGRES_HOST` value with the database endpoint produced by Terraform.

The database name and username must match the values supplied to the RDS module.

## Sensitive Variables

The database password, GitHub token, and Django secret key must not be committed to Git.

Example PowerShell environment variable:

```powershell
$env:TF_VAR_db_password = "YOUR_DATABASE_PASSWORD"
```

The root `.gitignore` excludes `.tfvars` files, Terraform state files, and local Terraform working directories.

Terraform state may contain sensitive values and must be protected.

## Validation

The following commands validate the infrastructure root without creating AWS resources:

```powershell
terraform fmt -recursive
terraform init -backend=false
terraform validate
```

Validate the platform root separately:

```powershell
Set-Location .\platform
terraform init -backend=false
terraform validate
Set-Location ..
```

Validate the Django Helm chart:

```powershell
helm lint .\charts\django-app
helm template django-app .\charts\django-app
```

These commands check formatting, Terraform configuration, and Helm chart rendering. They do not deploy infrastructure or applications.

## Outputs

The RDS module exposes:

| Output | Description |
|---|---|
| `database_type` | Selected database type: `rds` or `aurora` |
| `endpoint` | Database endpoint |
| `port` | Database connection port |
| `database_name` | Initial database name |
| `security_group_id` | Database Security Group ID |
| `subnet_group_name` | DB Subnet Group name |
| `rds_instance_id` | Standard RDS instance ID, or null for Aurora |
| `aurora_cluster_id` | Aurora cluster ID, or null for standard RDS |
| `aurora_writer_id` | Aurora writer instance ID, or null for standard RDS |

The root configuration exposes the database outputs together with ECR and EKS information.

## Important Notes

- The reusable RDS module supports both standard RDS and Aurora.
- The root configuration creates the VPC required by the RDS module.
- The platform root requires an existing EKS cluster.
- The database uses private subnets and is not publicly accessible.
- The Django application connects to the external RDS database.
- The in-cluster PostgreSQL deployment is disabled by default.
- Actual engine versions and instance classes must be supported by AWS in the selected region.
- Terraform state and secret variable files must not be committed to Git.
- Static validation does not create AWS resources.
