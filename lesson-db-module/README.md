# Flexible Terraform Database Module

## Overview

This project contains a reusable Terraform module for creating AWS databases.

The module supports two database deployment modes:

| Setting | Resources created |
|---|---|
| `use_aurora = false` | Amazon RDS DB instance |
| `use_aurora = true` | Aurora cluster and one writer instance |

Both modes create:
- DB Subnet Group.
- Database Security Group.
- Database Parameter Group(s).

The module supports PostgreSQL and MySQL engines.

## Project structure

```text
lesson-db-module/
├── backend.tf
├── main.tf
├── outputs.tf
├── variables.tf
├── versions.tf
├── README.md
└── modules/
    └── rds/
        ├── aurora.tf
        ├── outputs.tf
        ├── rds.tf
        ├── shared.tf
        └── variables.tf
```

## Requirements

- Terraform >= 1.9.0
- AWS provider ~> 5.0
- An existing VPC.
- At least two private subnet IDs in different Availability Zones.
- AWS credentials configured if you intend to deploy the infrastructure.

This homework uses local Terraform state. No S3 backend resources are required.

## Module usage

The root `main.tf` demonstrates how to call the module:

```hcl
module "rds" {
  source = "./modules/rds"

  name           = var.database_name
  use_aurora     = var.use_aurora
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class
  multi_az       = var.multi_az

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
}
```

## Variables

### Database configuration

| Variable | Type | Default | Description |
|---|---|---|---|
| `name` | string | `app-db` | Database resource name prefix |
| `use_aurora` | bool | `false` | Select Aurora or standard RDS |
| `engine` | string | `postgres` | Database engine |
| `engine_version` | string | `16` | Engine version |
| `instance_class` | string | `db.t3.micro` | Database instance class |
| `multi_az` | bool | `false` | Multi-AZ for standard RDS |
| `db_name` | string | `appdb` | Initial database name |
| `username` | string | `dbadmin` | Master username |
| `password` | string | Required | Sensitive master password |
| `port` | number | `0` | Database port; automatically selected when zero |

### Networking

| Variable | Type | Default | Description |
|---|---|---|---|
| `vpc_id` | string | Required | Existing VPC ID |
| `subnet_ids` | list(string) | Required | At least two private subnet IDs |
| `allowed_cidr_blocks` | list(string) | `[]` | CIDR blocks allowed to access the database |

### Storage

| Variable | Type | Default | Description |
|---|---|---|---|
| `allocated_storage` | number | `20` | Standard RDS allocated storage in GB |
| `max_allocated_storage` | number | `100` | Standard RDS maximum autoscaled storage |
| `storage_type` | string | `gp3` | Standard RDS storage type |

### Parameter groups

| Variable | Type | Default | Description |
|---|---|---|---|
| `parameter_group_family` | string | `postgres16` | Standard RDS parameter group family |
| `aurora_cluster_parameter_group_family` | string | `aurora-postgresql16` | Aurora cluster parameter group family |
| `aurora_instance_parameter_group_family` | string | `aurora-postgresql16` | Aurora instance parameter group family |
| `parameter_overrides` | map(string) | `{}` | Custom engine-specific parameter values |

### Additional settings

| Variable | Type | Default | Description |
|---|---|---|---|
| `backup_retention_period` | number | `7` | Aurora backup retention in days |
| `deletion_protection` | bool | `false` | Enable deletion protection |
| `skip_final_snapshot` | bool | `true` | Skip final snapshot on deletion |
| `apply_immediately` | bool | `false` | Apply modifications immediately |
| `tags` | map(string) | `{}` | Resource tags |

The root configuration additionally defines `aws_region`, defaulting to `eu-north-1`, and variables for passing the module inputs.

## How to select the database type

### Option 1: Standard PostgreSQL RDS

```hcl
use_aurora     = false
engine         = "postgres"
engine_version = "16.4"
instance_class = "db.t3.micro"
multi_az       = false
parameter_group_family = "postgres16"
```

Terraform creates:
- `aws_db_instance`
- `aws_db_parameter_group`
- `aws_db_subnet_group`
- `aws_security_group`

### Option 2: Aurora PostgreSQL

```hcl
use_aurora  = true
engine      = "aurora-postgresql"
engine_version = "16.4"
instance_class = "db.t3.medium"

aurora_cluster_parameter_group_family  = "aurora-postgresql16"
aurora_instance_parameter_group_family = "aurora-postgresql16"
```

Terraform creates:
- `aws_rds_cluster`
- `aws_rds_cluster_instance` (writer)
- `aws_rds_cluster_parameter_group`
- `aws_db_parameter_group` (Aurora instance parameters)
- `aws_db_subnet_group`
- `aws_security_group`

Aurora provides high availability through its cluster architecture. The `multi_az` variable applies to standard RDS, not Aurora.

## How to select MySQL

For standard MySQL RDS, use:

```hcl
use_aurora = false
engine = "mysql"
engine_version = "8.0.39"
parameter_group_family = "mysql8.0"
```

For Aurora MySQL, use:

```hcl
use_aurora = true
engine = "aurora-mysql"
engine_version = "8.0.mysql_aurora.3.x"
aurora_cluster_parameter_group_family = "aurora-mysql8.0"
aurora_instance_parameter_group_family = "aurora-mysql8.0"
```

The exact engine version and instance class must be supported by the selected AWS region. Check the AWS RDS engine version availability before deployment.

When switching database engines, update the matching parameter group family as well.

## Database parameters

The `parameter_overrides` variable accepts a map of engine-specific parameter names and values.

Example for PostgreSQL:

```hcl
parameter_overrides = {
  max_connections = "100"
  log_statement   = "all"
}
```

Parameter names and values must be supported by the selected engine and parameter group family. Some changes require a database reboot.

## Sensitive variables

The database password is a sensitive Terraform variable.

For PowerShell, supply it through an environment variable:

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

`terraform init` downloads the required provider. `terraform validate` checks the configuration syntax and internal consistency.

Do not run `terraform apply` unless you intentionally want to create real AWS resources.

## Outputs

The module exposes:
- `database_type`
- `endpoint`
- `port`
- `database_name`
- `security_group_id`
- `subnet_group_name`
- `rds_instance_id`
- `aurora_cluster_id`
- `aurora_writer_id`

The root configuration exposes the database type, endpoint, port, security group ID, RDS instance ID, and Aurora cluster ID.

## Important notes

- The module expects an existing VPC and private subnets.
- At least two subnet IDs must be supplied.
- The default security group allows no inbound CIDR access. Configure `allowed_cidr_blocks` to permit access.
- Engine versions, parameter group families, and instance classes must match.
- Aurora and standard RDS use different Terraform resources and parameter group types.
- Terraform state may contain sensitive database information. Protect it appropriately.
