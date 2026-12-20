# Flexible Terraform Database Module

## Overview

This project demonstrates a reusable Terraform module for provisioning AWS relational databases.

The module supports two database deployment modes:

| Configuration        | Resources created                                 |
| -------------------- | ------------------------------------------------- |
| `use_aurora = false` | One standard Amazon RDS DB instance               |
| `use_aurora = true`  | One Amazon Aurora cluster and one writer instance |

Both deployment modes share the following resources:

- DB Subnet Group
- Database Security Group

The module also creates database parameter groups appropriate to the selected database type.

Supported database engines:

- PostgreSQL
- MySQL
- Aurora PostgreSQL
- Aurora MySQL

The database type, engine, engine version, instance class, networking, backup retention, and other settings are configurable through Terraform variables.

## Project Structure

```text
lesson-db-module/
├── .gitignore
├── .terraform.lock.hcl
├── README.md
├── backend.tf
├── main.tf
├── outputs.tf
├── variables.tf
├── versions.tf
├── charts/
│   └── django-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── configmap.yaml
│           ├── deployment.yaml
│           ├── hpa.yaml
│           ├── ingress.yaml
│           ├── migration-job.yaml
│           ├── postgres-deployment.yaml
│           ├── postgres-service.yaml
│           ├── pvc.yaml
│           └── service.yaml
└── modules/
    ├── s3-backend/
    │   ├── dynamodb.tf
    │   ├── outputs.tf
    │   ├── s3.tf
    │   └── variables.tf
    ├── vpc/
    │   ├── outputs.tf
    │   ├── routes.tf
    │   ├── variables.tf
    │   └── vpc.tf
    ├── ecr/
    │   ├── ecr.tf
    │   ├── outputs.tf
    │   └── variables.tf
    ├── eks/
    │   ├── aws_ebs_csi_driver.tf
    │   ├── eks.tf
    │   ├── outputs.tf
    │   └── variables.tf
    ├── rds/
    │   ├── aurora.tf
    │   ├── outputs.tf
    │   ├── rds.tf
    │   ├── shared.tf
    │   └── variables.tf
    ├── jenkins/
    │   ├── jenkins.tf
    │   ├── outputs.tf
    │   ├── providers.tf
    │   ├── values.yaml
    │   └── variables.tf
    └── argo_cd/
        ├── argocd.tf
        ├── outputs.tf
        ├── providers.tf
        ├── values.yaml
        ├── variables.tf
        └── charts/
            ├── Chart.yaml
            ├── values.yaml
            └── templates/
                ├── application.yaml
                └── repository.yaml
```

The root configuration currently demonstrates the reusable RDS module. The other infrastructure modules and Helm charts are included in the project structure but are not instantiated by the current root configuration.

## Requirements

- Terraform >= 1.9.0
- AWS provider ~> 5.0
- An existing AWS VPC
- At least two private subnet IDs in different Availability Zones
- AWS credentials configured if you intend to deploy the infrastructure

The current configuration uses local Terraform state. No S3 backend resources are required for validation.

## Module Architecture

The RDS module is divided into separate files according to responsibility:

| File           | Responsibility                                        |
| -------------- | ----------------------------------------------------- |
| `shared.tf`    | Shared DB Subnet Group and Security Group             |
| `rds.tf`       | Standard RDS instance and parameter group             |
| `aurora.tf`    | Aurora cluster, writer instance, and parameter groups |
| `variables.tf` | Module input variables and validation                 |
| `outputs.tf`   | Database outputs                                      |

Conditional resource creation is implemented using Terraform's `count` argument.

- When `use_aurora = false`, standard RDS resources are created.
- When `use_aurora = true`, Aurora resources are created instead.

Shared networking resources are created in both modes.

## Module Usage

The root `main.tf` demonstrates how to call the reusable module:

```hcl
module "rds" {
  source = "./modules/rds"

  name           = var.database_name
  use_aurora     = var.use_aurora
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class
  multi_az       = var.multi_az

  backup_retention_period = var.backup_retention_period

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  vpc_id              = var.vpc_id
  subnet_ids          = var.subnet_ids
  allowed_cidr_blocks = var.allowed_cidr_blocks

  parameter_group_family                 = var.parameter_group_family
  aurora_cluster_parameter_group_family  = var.aurora_cluster_parameter_group_family
  aurora_instance_parameter_group_family = var.aurora_instance_parameter_group_family
  parameter_overrides                    = var.parameter_overrides

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  tags = {
    Project = "lesson-db-module"
    Owner   = "student"
  }
}
```

## Module Variables

### Database Configuration

| Variable         | Type   | Default       | Description                                     |
| ---------------- | ------ | ------------- | ----------------------------------------------- |
| `name`           | string | `app-db`      | Database resource name prefix                   |
| `use_aurora`     | bool   | `false`       | Selects Aurora or standard RDS                  |
| `engine`         | string | `postgres`    | Database engine                                 |
| `engine_version` | string | `16`          | Database engine version                         |
| `instance_class` | string | `db.t3.micro` | Database instance class                         |
| `multi_az`       | bool   | `false`       | Enables Multi-AZ for standard RDS               |
| `db_name`        | string | `appdb`       | Initial database name                           |
| `username`       | string | `dbadmin`     | Master database username                        |
| `password`       | string | Required      | Sensitive master database password              |
| `port`           | number | `0`           | Database port; automatically selected when zero |

### Networking

| Variable              | Type         | Default  | Description                                           |
| --------------------- | ------------ | -------- | ----------------------------------------------------- |
| `vpc_id`              | string       | Required | Existing VPC ID                                       |
| `subnet_ids`          | list(string) | Required | Private subnet IDs in at least two Availability Zones |
| `allowed_cidr_blocks` | list(string) | `[]`     | CIDR blocks allowed to access the database            |

### Storage

| Variable                | Type   | Default | Description                                       |
| ----------------------- | ------ | ------- | ------------------------------------------------- |
| `allocated_storage`     | number | `20`    | Allocated storage in GB for standard RDS          |
| `max_allocated_storage` | number | `100`   | Maximum autoscaled storage in GB for standard RDS |
| `storage_type`          | string | `gp3`   | Storage type for standard RDS                     |

### Parameter Groups

| Variable                                 | Type        | Default               | Description                             |
| ---------------------------------------- | ----------- | --------------------- | --------------------------------------- |
| `parameter_group_family`                 | string      | `postgres16`          | Standard RDS parameter group family     |
| `aurora_cluster_parameter_group_family`  | string      | `aurora-postgresql16` | Aurora cluster parameter group family   |
| `aurora_instance_parameter_group_family` | string      | `aurora-postgresql16` | Aurora instance parameter group family  |
| `parameter_overrides`                    | map(string) | `{}`                  | Custom engine-specific parameter values |

### Backup and Additional Settings

| Variable                  | Type        | Default | Description                                                  |
| ------------------------- | ----------- | ------- | ------------------------------------------------------------ |
| `backup_retention_period` | number      | `7`     | Automated backup retention period in days for RDS and Aurora |
| `deletion_protection`     | bool        | `false` | Enables database deletion protection                         |
| `skip_final_snapshot`     | bool        | `true`  | Skips the final snapshot when deleting the database          |
| `apply_immediately`       | bool        | `false` | Applies database modifications immediately                   |
| `tags`                    | map(string) | `{}`    | Tags applied to database resources                           |

The root configuration also defines:

- `aws_region` — AWS region, default `eu-north-1`
- `database_name` — database resource name prefix
- `db_username` — database username
- `backup_retention_period` — backup retention period passed to the RDS module
- Other variables used to configure the module inputs

## Selecting the Database Type

### 1. Standard PostgreSQL RDS

```hcl
use_aurora     = false
engine         = "postgres"
engine_version = "16.4"
instance_class = "db.t3.micro"
multi_az       = false
parameter_group_family = "postgres16"
```

Resources created:

- `aws_db_instance`
- `aws_db_parameter_group`
- `aws_db_subnet_group`
- `aws_security_group`

### 2. Aurora PostgreSQL

```hcl
use_aurora     = true
engine         = "aurora-postgresql"
engine_version = "16.4"
instance_class = "db.t3.medium"

aurora_cluster_parameter_group_family  = "aurora-postgresql16"
aurora_instance_parameter_group_family = "aurora-postgresql16"
```

Resources created:

- `aws_rds_cluster`
- `aws_rds_cluster_instance` (writer)
- `aws_rds_cluster_parameter_group`
- `aws_db_parameter_group` (Aurora instance parameters)
- `aws_db_subnet_group`
- `aws_security_group`

Aurora provides cluster-based availability. The `multi_az` variable applies to standard RDS and is not used to configure Aurora availability.

## Selecting MySQL

For standard MySQL RDS:

```hcl
use_aurora = false
engine = "mysql"
engine_version = "8.0.39"
parameter_group_family = "mysql8.0"
```

For Aurora MySQL:

```hcl
use_aurora = true
engine = "aurora-mysql"
engine_version = "8.0.mysql_aurora.3.x"

aurora_cluster_parameter_group_family = "aurora-mysql8.0"
aurora_instance_parameter_group_family = "aurora-mysql8.0"
```

The exact engine version, parameter group family, and instance class must be supported by AWS in the selected region.

When changing the database engine, update the corresponding parameter group family as well.

## Database Parameter Overrides

The `parameter_overrides` variable accepts a map of engine-specific parameter names and values.

Example:

```hcl
parameter_overrides = {
  max_connections = "100"
  log_statement   = "all"
}
```

Parameter names and values must be supported by the selected database engine and parameter group family. Some changes may require a database reboot.

## Sensitive Variables

The database password is declared as a sensitive Terraform variable.

For PowerShell, it can be supplied through an environment variable:

```powershell
$env:TF_VAR_db_password = "YOUR_DATABASE_PASSWORD"
```

Do not commit real passwords, `.tfvars` files containing secrets, or Terraform state files to Git.

## Validation

The following commands format and validate the Terraform configuration without creating AWS resources:

```powershell
cd .\lesson-db-module
terraform fmt -recursive
terraform init -backend=false
terraform validate
```

- `terraform fmt -recursive` formats Terraform files.
- `terraform init -backend=false` initializes Terraform without configuring a remote backend.
- `terraform validate` checks the configuration syntax and internal consistency.

The configuration was validated successfully using `terraform validate`.

No `terraform apply` was required for this homework validation.

## Outputs

The RDS module exposes:

| Output              | Description                                         |
| ------------------- | --------------------------------------------------- |
| `database_type`     | Selected database type: `rds` or `aurora`           |
| `endpoint`          | Database endpoint                                   |
| `port`              | Database connection port                            |
| `database_name`     | Initial database name                               |
| `security_group_id` | Database Security Group ID                          |
| `subnet_group_name` | DB Subnet Group name                                |
| `rds_instance_id`   | Standard RDS instance ID, or null for Aurora        |
| `aurora_cluster_id` | Aurora cluster ID, or null for standard RDS         |
| `aurora_writer_id`  | Aurora writer instance ID, or null for standard RDS |

The root configuration exposes the database type, endpoint, port, Security Group ID, RDS instance ID, and Aurora cluster ID.

## Important Notes

- The module expects an existing VPC and private subnets.
- At least two subnet IDs must be provided.
- The Security Group does not allow inbound CIDR access by default. Configure `allowed_cidr_blocks` to permit database connections.
- Standard RDS and Aurora use different Terraform resources and parameter group types.
- Engine versions, parameter group families, and instance classes must be compatible.
- The module supports both standard RDS and Aurora through conditional resource creation.
- Terraform state can contain sensitive database information and must be protected.
- The current root configuration is intended to demonstrate the RDS module; the other infrastructure modules are included in the repository structure but are not currently called from root `main.tf`.
