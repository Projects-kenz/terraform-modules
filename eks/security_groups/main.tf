resource "aws_security_group" "cluster" {
  name        = "${var.project_name}-eks-cluster-sg"
  description = "Security group for EKS cluster"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.project_name}-eks-cluster-sg"
  })
}

resource "aws_security_group_rule" "node_to_cluster" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  security_group_id        = aws_security_group.cluster.id
  source_security_group_id = aws_security_group.worker_nodes.id
  description              = "All traffic from worker nodes"
}

resource "aws_security_group_rule" "bastion_to_cluster" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.cluster.id
  source_security_group_id = var.bastion_sg_id
  description              = "Allow inbound HTTPS traffic from bastion host"
}

resource "aws_security_group_rule" "cluster_egress" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.cluster.id
  description       = "Allow all outbound traffic for EKS cluster ENIs"
}

# Worker Nodes Security Group
resource "aws_security_group" "worker_nodes" {
  name        = "${var.project_name}-worker-nodes-sg"
  description = "Security group for EKS worker nodes"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.project_name}-worker-nodes-sg"
  })
}

# SSH from bastion
resource "aws_security_group_rule" "bastion_to_worker" {
  type                     = "ingress"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  security_group_id        = aws_security_group.worker_nodes.id
  source_security_group_id = var.bastion_sg_id
  description              = "Allow SSH from bastion host"
}

# Control plane to worker nodes (kubelet)
resource "aws_security_group_rule" "cluster_to_worker_kubelet" {
  type                     = "ingress"
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
  security_group_id        = aws_security_group.worker_nodes.id
  source_security_group_id = aws_security_group.cluster.id
  description              = "Allow control plane to kubelet"
}

# Control plane to worker nodes (pods)
resource "aws_security_group_rule" "cluster_to_worker" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  security_group_id        = aws_security_group.worker_nodes.id
  source_security_group_id = aws_security_group.cluster.id
  description              = "Control plane to pods"
}

# Worker to worker (all traffic)
resource "aws_security_group_rule" "worker_to_worker_all" {
  type              = "ingress"
  from_port         = 0
  to_port           = 65535
  protocol          = "-1"
  self              = true
  security_group_id = aws_security_group.worker_nodes.id
  description       = "Allow all traffic between worker nodes"
}

# ALB to worker nodes
resource "aws_security_group_rule" "alb_to_worker" {
  for_each = { for idx, cidr in var.public_subnets : idx => cidr }

  type              = "ingress"
  from_port         = 30000
  to_port           = 32767
  protocol          = "tcp"
  security_group_id = aws_security_group.worker_nodes.id
  cidr_blocks       = [each.value]
  description       = "Allow traffic from ALB (NodePort range)"
}

# Worker nodes to control plane
resource "aws_security_group_rule" "worker_to_cluster" {
  type                     = "egress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.worker_nodes.id
  source_security_group_id = aws_security_group.cluster.id
  description              = "Allow worker nodes to reach control plane"
}

# Worker nodes to internet (HTTPS)
resource "aws_security_group_rule" "worker_egress_https" {
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.worker_nodes.id
  description       = "Allow HTTPS to internet"
}

# Worker nodes to internet (HTTP)
resource "aws_security_group_rule" "worker_egress_http" {
  type              = "egress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.worker_nodes.id
  description       = "Allow HTTP to internet"
}

# DNS UDP
resource "aws_security_group_rule" "worker_to_dns_udp" {
  type              = "egress"
  from_port         = 53
  to_port           = 53
  protocol          = "udp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.worker_nodes.id
  description       = "Allow DNS queries (UDP)"
}

# DNS TCP
resource "aws_security_group_rule" "worker_to_dns_tcp" {
  type              = "egress"
  from_port         = 53
  to_port           = 53
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.worker_nodes.id
  description       = "Allow DNS queries (TCP)"
}

# Worker to worker (all outbound)
resource "aws_security_group_rule" "worker_to_worker_egress" {
  type              = "egress"
  from_port         = 0
  to_port           = 65535
  protocol          = "-1"
  self              = true
  security_group_id = aws_security_group.worker_nodes.id
  description       = "Allow all outbound to other workers"
}