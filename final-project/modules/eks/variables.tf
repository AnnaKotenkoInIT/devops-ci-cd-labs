variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.37"
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EKS control plane"
  type        = list(string)
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "t3.small"
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 3
}

variable "public_access_cidrs" {
  description = "Public IPv4 CIDRs allowed to access the Kubernetes API"
  type        = list(string)
}

variable "ecr_repository_arn" {
  description = "ARN of the ECR repository Jenkins agents can push images to"
  type        = string
}
