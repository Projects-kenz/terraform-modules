variable "project_name" {
  description = "Project name for resource naming and tagging"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_version" {
  description = "EKS cluster version"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for node group"
  type        = list(string)
}

variable "node_role_arn" {
  description = "IAM role ARN for nodes"
  type        = string
}

variable "node_security_group_id" {
  description = "Security group ID for nodes"
  type        = string
}

variable "bastion_sg_id" {
  description = "Security group ID of bastion host"
  type        = string
}

variable "key_name" {
  description = "Key pair name for SSH access"
  type        = string
}

# Node group configuration
variable "desired_size" {
  description = "Desired number of nodes"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of nodes"
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum number of nodes"
  type        = number
  default     = 2
}

variable "instance_types" {
  description = "Instance types for nodes"
  type        = string
  default     = "t3.small"
}

variable "ami_type" {
  description = "AMI type for nodes"
  type        = string
  default     = "AL2_x86_64"
}

variable "disk_size" {
  description = "Disk size for nodes (GB)"
  type        = number
  default     = 20
}

variable "capacity_type" {
  description = "Capacity type (ON_DEMAND or SPOT)"
  type        = string
  default     = "SPOT"
}

variable "labels" {
  description = "Labels for nodes"
  type        = map(string)
  default     = {
    role         = "worker-node"
    type         = "cpu"
    instance_type = "t3.small"
  }
}

variable "max_unavailable" {
  description = "Maximum unavailable nodes during update"
  type        = number
  default     = 1
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}