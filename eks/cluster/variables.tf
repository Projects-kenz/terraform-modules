variable "project_name" {
  description = "Project name for resource naming and tagging"
  type        = string
}

variable "cluster_name" {
  description = "EKS Cluster name"
  type        = string
}

variable "cluster_version" {
  description = "EKS Cluster version"
  type        = string
  default     = "1.29"
}

variable "vpc_id" {
  description = "VPC ID where EKS will be deployed"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for EKS"
  type        = list(string)
}

variable "cluster_role_arn" {
  description = "IAM role ARN for EKS cluster"
  type        = string
}

variable "enabled_cluster_log_types" {
  description = "List of enabled cluster log types"
  type        = list(string)
  default     = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]
}

variable "service_ipv4_cidr" {
  description = "CIDR block for Kubernetes service IPs"
  type        = string
  default     = "10.100.0.0/16"
}

variable "kms_key_arn" {
  description = "KMS key ARN for EKS secrets encryption"
  type        = string
}

variable "cluster_security_group_id" {
  description = "Security group ID for EKS cluster"
  type        = string
}

variable "create_timeout" {
  description = "Timeout duration for creating the EKS cluster"
  type        = string
  default     = "60m"
}

variable "update_timeout" {
  description = "Timeout duration for updating the EKS cluster"
  type        = string
  default     = "60m"
}

variable "delete_timeout" {
  description = "Timeout duration for deleting the EKS cluster"
  type        = string
  default     = "60m"
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}