output "cluster_security_group_id" {
  description = "EKS cluster security group ID"
  value       = aws_security_group.cluster.id
}

output "worker_nodes_security_group_id" {
  description = "EKS worker nodes security group ID"
  value       = aws_security_group.worker_nodes.id
}