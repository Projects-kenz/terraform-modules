output "cluster_id" {
  description = "EKS cluster ID"
  value       = module.cluster.cluster_id
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.cluster.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.cluster.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "EKS cluster certificate authority data"
  value       = module.cluster.cluster_certificate_authority_data
}

output "cluster_security_group_id" {
  description = "EKS cluster security group ID"
  value       = module.security_groups.cluster_security_group_id
}

output "worker_nodes_security_group_id" {
  description = "EKS worker nodes security group ID"
  value       = module.security_groups.worker_nodes_security_group_id
}

output "node_group_id" {
  description = "EKS node group ID"
  value       = module.node_group.node_group_id
}

output "cluster_autoscaler_role_arn" {
  description = "Cluster autoscaler IAM role ARN"
  value       = module.iam.cluster_autoscaler_role_arn
}

output "ebs_csi_driver_role_arn" {
  description = "EBS CSI driver IAM role ARN"
  value       = module.addons.ebs_csi_driver_role_arn
}