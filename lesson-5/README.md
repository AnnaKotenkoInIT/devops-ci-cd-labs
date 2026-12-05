# Lesson 5: Infrastructure as Code with Terraform

## Project Overview

This project demonstrates the use of Infrastructure as Code (IaC) with Terraform and Amazon Web Services (AWS).

The infrastructure is organized into reusable Terraform modules and includes:

- Amazon S3 bucket for remote Terraform state storage.
- Amazon DynamoDB table for Terraform state locking.
- Amazon VPC with public and private subnets.
- Internet Gateway and NAT Gateway.
- Public and private route tables.
- Amazon Elastic Container Registry (ECR) repository.

**AWS Region:** `eu-north-1`

## Project Structure

```text
lesson-5/
├── main.tf
├── backend.tf
├── outputs.tf
├── README.md
└── modules/
    ├── s3-backend/
    │   ├── s3.tf
    │   ├── dynamodb.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── vpc/
    │   ├── vpc.tf
    │   ├── routes.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── ecr/
        ├── ecr.tf
        ├── variables.tf
        └── outputs.tf
```

## Terraform Modules

### 1. S3 Backend Module

The `s3-backend` module creates:

- An Amazon S3 bucket for storing Terraform state.
- S3 bucket versioning to preserve previous state versions.
- Server-side encryption using AES256.
- Public access blocking for security.
- An Amazon DynamoDB table for state locking.

### 2. VPC Module

The `vpc` module creates a virtual private cloud with the following configuration:

- VPC CIDR: `10.0.0.0/16`.
- Three public subnets:
  - `10.0.1.0/24`
  - `10.0.2.0/24`
  - `10.0.3.0/24`
- Three private subnets:
  - `10.0.4.0/24`
  - `10.0.5.0/24`
  - `10.0.6.0/24`
- Three Availability Zones:
  - `eu-north-1a`
  - `eu-north-1b`
  - `eu-north-1c`
- Internet Gateway for internet access from public subnets.
- NAT Gateway for outbound internet access from private subnets.
- Public and private route tables with subnet associations.

One NAT Gateway is shared by all private subnets to reduce infrastructure costs.

### 3. ECR Module

The `ecr` module creates an Amazon Elastic Container Registry repository:

- Repository name: `lesson-5-ecr`.
- Image scanning on push is enabled.
- AES256 encryption is configured.
- A repository access policy is attached.

## Remote State Configuration

Terraform state is stored remotely in an Amazon S3 bucket.

The backend configuration uses:

- S3 bucket: `annakotenko-devops-lesson-5-tfstate-215493805618`
- State key: `lesson-5/terraform.tfstate`
- AWS region: `eu-north-1`
- DynamoDB table: `terraform-locks`
- State encryption: enabled.

The S3 bucket has versioning enabled. DynamoDB provides state locking to prevent concurrent Terraform operations from modifying the state simultaneously.

The backend resources are created before configuring the remote backend.

## Prerequisites

- Terraform CLI installed.
- AWS CLI installed and configured.
- AWS credentials available through the `admin` profile.
- Permissions to create and manage the required AWS resources.

## Deployment

Run the following commands from the `lesson-5` directory.

### 1. Initialize Terraform

```powershell
terraform init
```

### 2. Format Terraform files

```powershell
terraform fmt -recursive
```

### 3. Validate the configuration

```powershell
terraform validate
```

### 4. Review the execution plan

```powershell
terraform plan
```

### 5. Apply the configuration

```powershell
terraform apply
```

Review the proposed changes and confirm the operation when prompted.

### 6. Display outputs

```powershell
terraform output
```

The outputs include S3 bucket information, the DynamoDB table name, VPC ID, subnet IDs, gateway IDs, and ECR repository URL.

## Destroying Infrastructure

To remove the infrastructure, run:

```powershell
terraform destroy
```

**Important:** The S3 bucket and DynamoDB table used by the remote backend are also managed by this Terraform configuration. Do not destroy these backend resources while Terraform is still using the S3 backend.

Before destroying all resources, migrate the Terraform state back to local storage:

1. Rename `backend.tf` to `backend.tf.disabled`.
2. Run:

```powershell
terraform init -migrate-state
```

3. Confirm migration when prompted.
4. Run:

```powershell
terraform destroy
```

This allows Terraform to use local state while removing the backend resources.

## Notes

- The AWS region is configured as `eu-north-1`.
- The project uses reusable Terraform modules.
- The NAT Gateway may incur hourly and data processing charges.
- The `.terraform` directory and state files should not be committed to Git.
- The `.terraform.lock.hcl` file should be committed to ensure consistent provider versions.
