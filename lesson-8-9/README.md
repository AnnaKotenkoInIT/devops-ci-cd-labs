# Lesson 8–9: Jenkins CI/CD and Argo CD GitOps

## Overview

This project demonstrates the infrastructure and CI/CD architecture for deploying a Django application to Amazon EKS using Terraform, Jenkins, Kaniko, Amazon ECR, Helm, and Argo CD.

The infrastructure and application source code are maintained in this repository. The Kubernetes application Helm chart is maintained in a separate GitOps repository.

## Repositories

- Infrastructure and application source: https://github.com/AnnaKotenkoInIT/devops-ci-cd-labs
- GitOps repository: https://github.com/AnnaKotenkoInIT/devops-ci-cd-gitops

## Architecture

The intended CI/CD workflow:

1. Terraform provisions AWS infrastructure, including VPC, EKS, and ECR.
2. Jenkins is installed in Kubernetes using Helm.
3. Jenkins uses Kubernetes agents to run pipeline tasks.
4. Kaniko builds the Django Docker image.
5. The image is pushed to Amazon ECR.
6. Jenkins updates the image tag in the separate GitOps repository.
7. Argo CD monitors the GitOps repository and synchronizes the Helm chart to Kubernetes.

## Project Structure

```text
lesson-8-9/
├── app/                  # Django application and Dockerfile
├── bootstrap/            # Terraform remote backend resources
├── charts/
│   └── django-app/       # Django Helm chart
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   ├── eks/
│   ├── jenkins/
│   └── argo_cd/
├── backend.tf
├── main.tf
├── outputs.tf
├── storage_class.tf
└── Jenkinsfile
```

## Technologies

- Terraform
- AWS VPC, EKS, ECR, IAM
- Kubernetes
- Helm
- Jenkins
- Kaniko
- Argo CD
- Django
- PostgreSQL
- GitHub

## AWS Infrastructure

Terraform configuration includes:

- VPC with public and private subnets.
- Internet Gateway and NAT Gateway.
- Amazon EKS cluster and managed node group.
- Amazon ECR repository with image scanning.
- IAM roles and policies for EKS and Jenkins agents.
- EKS Pod Identity configuration.
- EBS CSI driver and Kubernetes storage class.
- Jenkins installation through Helm.
- Argo CD installation through Helm.
- Metrics Server for Kubernetes autoscaling.

**AWS region:** `eu-north-1`

The Terraform backend was configured to use an S3 bucket and a DynamoDB lock table.

## Django Application and Helm Chart

The Django application source and Dockerfile are located in `app/`.

The Helm chart is located in the separate GitOps repository under:

```text
charts/django-app/
```

The chart includes templates for:

- Django Deployment and Service.
- ConfigMap for application configuration.
- PostgreSQL Deployment and Service.
- PersistentVolumeClaim.
- Database migration Job.
- Horizontal Pod Autoscaler.
- Optional Ingress.

The intended HPA configuration uses a minimum of 2 replicas, a maximum of 6 replicas, and a target CPU utilization of 70%.

Application secrets are intended to be supplied through a Kubernetes Secret and are not committed to the repository.

## Jenkins CI/CD Pipeline

The pipeline is defined in `Jenkinsfile`.

Its intended stages are:

1. **Checkout** — retrieves the source code.
2. **Build and Push Image** — uses Kaniko to build the Django image and push it to Amazon ECR.
3. **Update GitOps Helm Values** — updates the image tag in the separate GitOps repository and pushes the change to its `main` branch.

Jenkins was installed in the EKS cluster. A Pipeline job was configured to load the Jenkinsfile from this repository.

### Execution Limitation

The Jenkins pipeline did not complete successfully.

The Jenkins Kubernetes agent pod remained in the `Pending` state because the EKS worker nodes did not have sufficient available memory and pod capacity. Kubernetes reported scheduling errors including `Insufficient memory` and `Too many pods`.

As a result, a successful image build and push to ECR, an automated GitOps repository update, and a completed Argo CD application synchronization were not verified.

## Argo CD

Argo CD was installed in the EKS cluster using Terraform and Helm.

An Argo CD Application was configured to monitor:

- Repository: `https://github.com/AnnaKotenkoInIT/devops-ci-cd-gitops.git`
- Branch: `main`
- Chart path: `charts/django-app`
- Destination namespace: `default`

The Argo CD components were observed running. However, successful synchronization and application health (`Synced` / `Healthy`) were not verified because the CI pipeline did not complete.

## Deployment and Cleanup Status

The following infrastructure components were successfully provisioned during the exercise:

- AWS VPC and networking resources.
- Amazon EKS cluster and managed worker nodes.
- Amazon ECR repository.
- Jenkins and Argo CD Helm releases.
- Supporting IAM and Kubernetes resources.

The Terraform destroy operation was subsequently run to remove the deployed infrastructure.

The EKS cluster, worker nodes, VPC resources, and Helm releases were removed. The Helm uninstall reported that Argo CD CRDs were retained due to their resource policy.

The versioned S3 backend bucket required manual removal of its object versions and delete markers. The bucket was subsequently confirmed absent. The DynamoDB lock table was already absent during the final Terraform cleanup.

The remote backend is no longer available, so the existing Terraform configuration cannot be reinitialized against that deleted backend without recreating the backend resources.

## Verification Notes

The following were verified during the exercise:

- Terraform infrastructure deployment completed.
- EKS worker nodes reached the `Ready` state.
- Jenkins controller pod started.
- Argo CD components started.
- Jenkins pipeline configuration was retrieved from Git.
- The Jenkins Kubernetes agent could not be scheduled because of cluster resource constraints.
- AWS infrastructure cleanup was performed.

The following were not verified:

- Successful Jenkins pipeline completion.
- Successful Docker image push to Amazon ECR.
- Automated image tag update in the GitOps repository.
- Argo CD application reaching `Synced` and `Healthy`.
- Successful access to the deployed Django application.

## Screenshots

Screenshots of the deployment and verification stages can be added here if available.

## Conclusion

This exercise covers the Terraform configuration and deployment architecture for a Kubernetes-based CI/CD and GitOps workflow using Jenkins, Kaniko, Amazon ECR, Helm, and Argo CD.

The AWS infrastructure and the Jenkins and Argo CD components were deployed. The end-to-end pipeline could not be completed because the Kubernetes worker nodes lacked sufficient resources to schedule the Jenkins agent. The infrastructure was then removed to avoid ongoing AWS costs.
