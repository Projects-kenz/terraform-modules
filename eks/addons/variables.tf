variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "oidc_provider_arn" {
  description = "OIDC provider ARN for IRSA"
  type        = string
}

variable "oidc_provider_url" {
  description = "OIDC provider URL"
  type        = string
}

variable "depends_on_node_group" {
  description = "Node group resource to depend on"
  type        = string
}

# Addon versions
variable "vpc_cni_version" {
  description = "Version of the AWS VPC CNI plugin"
  type        = string
  default     = "v1.20.4-eksbuild.1"
}

variable "core_dns_version" {
  description = "Version of the CoreDNS addon"
  type        = string
  default     = "v1.11.4-eksbuild.24"
}

variable "kube_proxy_version" {
  description = "Version of the Kube-Proxy addon"
  type        = string
  default     = "v1.29.15-eksbuild.16"
}

variable "ebs_csi_driver_version" {
  description = "Version of the AWS EBS CSI Driver addon"
  type        = string
  default     = "v1.51.0-eksbuild.1"
}

variable "efs_csi_driver_version" {
  description = "Version of the AWS EFS CSI Driver addon"
  type        = string
  default     = "v2.1.13-eksbuild.1"
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}