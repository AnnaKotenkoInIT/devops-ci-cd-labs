# Lesson 8–9: Jenkins CI/CD and Argo CD GitOps

## Overview

This project demonstrates an infrastructure and CI/CD architecture for deploying a Django application to Amazon EKS using Terraform, Jenkins, Kaniko, Amazon ECR, Helm, and Argo CD.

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

### CI/CD Workflow Diagram

```mermaid
flowchart TD
    A[Developer pushes code to GitHub] --> B[Jenkins Pipeline]
    B --> C[Checkout source code]
    C --> D[Kaniko builds Docker image]
    D --> E[Push image to Amazon ECR]
    E --> F[Update image tag in GitOps repository]
    F --> G[Argo CD detects Git change]
    G --> H[Helm chart synchronization]
    H --> I[Application deployed to Amazon EKS]
```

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
├── variables.tf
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

The Terraform backend was configured to use an S3 bucket and state locking.

## Django Application and Helm Chart

The Django application source and Dockerfile are located in `app/`.

The Helm chart is maintained in the separate GitOps repository under:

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

Application secrets are intended to be supplied through Kubernetes Secrets and are not committed to the repository.

## Terraform Deployment Instructions

The following commands document the intended deployment procedure. They are provided for reference only.

**Important:** The AWS infrastructure and remote backend created during this exercise have already been destroyed. The S3 backend must be recreated before Terraform can initialize using the configured remote backend. Do not run these commands in the current cleaned-up environment.

### 1. Configure AWS CLI

Configure the AWS CLI with an appropriate AWS profile and credentials.

```powershell
aws configure --profile admin
```

Check the configured identity:

```powershell
aws sts get-caller-identity --profile admin
```

### 2. Bootstrap the Terraform Backend

The bootstrap configuration creates the remote Terraform state storage resources.

```powershell
cd lesson-8-9/bootstrap
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

The bootstrap resources include an S3 bucket for Terraform state and state locking configuration.

### 3. Initialize the Main Terraform Configuration

After the backend resources have been created, initialize the main Terraform configuration.

```powershell
cd ..
terraform init
terraform fmt -check
terraform validate
```

### 4. Configure Sensitive Variables

The GitHub token is passed through a sensitive Terraform variable and should not be committed to source control.

For a PowerShell session, the variable can be provided through an environment variable:

```powershell
$env:TF_VAR_github_token = "YOUR_GITHUB_TOKEN"
```

Use a GitHub token with the permissions required to access and update the GitOps repository.

### 5. Review and Apply Infrastructure

Review the proposed infrastructure changes before deployment.

```powershell
terraform plan
terraform apply
```

After deployment, Terraform outputs can be inspected with:

```powershell
terraform output
```

## Jenkins CI/CD Pipeline

The pipeline is defined in `Jenkinsfile`.

Its intended stages are:

1. **Checkout** — retrieves the source code.
2. **Build and Push Image** — uses Kaniko to build the Django image and push it to Amazon ECR.
3. **Update GitOps Helm Values** — updates the image tag in the separate GitOps repository and pushes the change to its `main` branch.

The image is tagged using a unique Jenkins build number rather than relying on the `latest` tag.

### Jenkins Configuration

Jenkins is installed in Kubernetes using the Jenkins Helm chart.

Jenkins Configuration as Code (JCasC) is used to configure:

- GitHub credentials with the ID `github-token`.
- The `django-ci-cd` Pipeline job.
- The GitHub repository containing the Jenkinsfile.
- The pipeline script path: `lesson-8-9/Jenkinsfile`.

The GitHub token is supplied through a sensitive Terraform variable.

### Access Jenkins

When the EKS cluster is running, Jenkins can be accessed through port forwarding:

```powershell
kubectl -n jenkins port-forward svc/jenkins 8080:8080
```

Open the following address in a browser:

```text
http://localhost:8080
```

### Verify Jenkins Job

1. Open the Jenkins dashboard.
2. Find the `django-ci-cd` Pipeline job.
3. Open the job.
4. Select **Build Now** to start the pipeline.
5. Open **Console Output** to inspect the execution logs.
6. Check the pipeline stages and their results.

The expected pipeline stages are:

- Checkout.
- Build and Push Image.
- Update GitOps Helm Values.

## Argo CD

Argo CD is installed in the EKS cluster using Terraform and Helm.

An Argo CD Application is configured to monitor:

- Repository: `https://github.com/AnnaKotenkoInIT/devops-ci-cd-gitops.git`
- Branch: `main`
- Chart path: `charts/django-app`
- Destination namespace: `default`

Automated synchronization is enabled with:

- `prune: true`
- `selfHeal: true`

### Access Argo CD

When the EKS cluster is running, use port forwarding:

```powershell
kubectl -n argocd port-forward svc/argocd-server 8081:443
```

Open:

```text
https://localhost:8081
```

The browser may display a certificate warning because the local port-forward connection uses the Argo CD server certificate.

### Retrieve the Initial Admin Password

Run:

```powershell
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }
```

The default username is:

```text
admin
```

### Verify Argo CD Application

Check the Application resource:

```powershell
kubectl get applications -n argocd
```

Check its detailed status:

```powershell
kubectl get application django-app -n argocd -o yaml
```

Expected successful deployment status:

- **Sync Status:** `Synced`
- **Health Status:** `Healthy`

These statuses indicate that the application configuration in Git matches the resources deployed in Kubernetes and that the application resources are healthy.

## Execution Limitations

The Jenkins pipeline did not complete successfully during the exercise.

The Jenkins Kubernetes agent pod remained in the `Pending` state because the EKS worker nodes did not have sufficient available memory and pod capacity.

Kubernetes reported scheduling errors including:

- `Insufficient memory`
- `Too many pods`

The resource requests for Jenkins agent containers were subsequently reduced to improve scheduling on smaller worker nodes.

However, a successful image build and push to ECR, an automated GitOps repository update, and a completed Argo CD application synchronization were not verified.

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
