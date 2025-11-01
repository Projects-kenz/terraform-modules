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

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for EKS"
  type        = list(string)
}

variable "public_subnets" {
  description = "List of public subnet CIDRs for security group rules"
  type        = list(string)
}

variable "bastion_sg_id" {
  description = "Security group ID of the bastion host"
  type        = string
}

variable "key_name" {
  description = "Key pair name for node group remote access"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for EKS secrets encryption"
  type        = string
}

# Node group variables
variable "node_group_desired_size" {
  description = "Desired number of nodes in the EKS node group"
  type        = number
  default     = 2
}

variable "node_group_max_size" {
  description = "Maximum number of nodes in the EKS node group"
  type        = number
  default     = 2
}

variable "node_group_min_size" {
  description = "Minimum number of nodes in the EKS node group"
  type        = number
  default     = 2
}

variable "node_group_ami_type" {
  description = "The AMI type for the EKS node group"
  type        = string
  default     = "AL2_x86_64"
}

variable "node_group_disk_size" {
  description = "The disk size (in GB) for the EKS node group instances"
  type        = number
  default     = 20
}

variable "node_group_instance_types" {
  description = "The instance types for the EKS node group"
  type        = string
  default     = "t3.small"
}

variable "node_group_capacity_type" {
  description = "The capacity type for the EKS node group"
  type        = string
  default     = "SPOT"
}

variable "node_group_labels" {
  description = "Labels to apply to the EKS worker nodes"
  type        = map(string)
  default     = {
    role         = "worker-node"
    type         = "cpu"
    instance_type = "t3.small"
  }
}

variable "max_unavailable" {
  description = "Maximum unavailable nodes during updates"
  type        = number
  default     = 1
}

# Cluster configuration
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

variable "create_cluster_timeout" {
  description = "Timeout duration for creating the EKS cluster"
  type        = string
  default     = "60m"
}

variable "delete_cluster_timeout" {
  description = "Timeout duration for deleting the EKS cluster"
  type        = string
  default     = "60m"
}

variable "update_cluster_timeout" {
  description = "Timeout duration for updating the EKS cluster"
  type        = string
  default     = "60m"
}

# Addon versions
variable "addon_vpc_cni_version" {
  description = "Version of the AWS VPC CNI plugin"
  type        = string
  default     = "v1.20.4-eksbuild.1"
}

variable "addon_core_dns_version" {
  description = "Version of the CoreDNS addon"
  type        = string
  default     = "v1.11.4-eksbuild.24"
}

variable "addon_kube_proxy_version" {
  description = "Version of the Kube-Proxy addon"
  type        = string
  default     = "v1.29.15-eksbuild.16"
}

variable "addon_aws_ebs_csi_driver_version" {
  description = "Version of the AWS EBS CSI Driver addon"
  type        = string
  default     = "v1.51.0-eksbuild.1"
}

variable "addon_aws_efs_csi_driver_version" {
  description = "Version of the AWS EFS CSI Driver addon"
  type        = string
  default     = "v2.1.13-eksbuild.1"
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}