resource "aws_eks_node_group" "main" {
  cluster_name    = var.cluster_name
  node_group_name = "${var.project_name}-node-group"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.private_subnet_ids

  scaling_config {
    desired_size = var.desired_size
    max_size     = var.max_size
    min_size     = var.min_size
  }

  instance_types = [var.instance_types]
  ami_type       = var.ami_type
  disk_size      = var.disk_size
  version        = var.cluster_version
  capacity_type  = var.capacity_type

  update_config {
    max_unavailable = var.max_unavailable
  }

  labels = var.labels

  remote_access {
    ec2_ssh_key               = var.key_name
    source_security_group_ids = [var.bastion_sg_id]
  }

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [scaling_config[0].desired_size]
  }

  tags = merge(var.tags, {
    Name                                    = "${var.project_name}-node-group"
    "k8s.io/cluster-autoscaler/enabled"     = "true"
    "k8s.io/cluster-autoscaler/${var.cluster_name}" = "owned"
  })
}