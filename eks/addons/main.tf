# EBS CSI Driver IAM Role
resource "aws_iam_role" "ebs_csi_driver" {
  name = "ebs-csi-driver-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.oidc_provider_url, "https://", "")}:sub" = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
          }
        }
      },
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "ebs_csi_driver" {
  role       = aws_iam_role.ebs_csi_driver.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

# Addons
resource "aws_eks_addon" "vpc_cni" {
  addon_name    = "vpc-cni"
  cluster_name  = var.cluster_name
  addon_version = var.vpc_cni_version

  depends_on = [var.depends_on_node_group]

  tags = var.tags
}

resource "aws_eks_addon" "core_dns" {
  addon_name    = "coredns"
  cluster_name  = var.cluster_name
  addon_version = var.core_dns_version

  depends_on = [
    var.depends_on_node_group,
    aws_eks_addon.vpc_cni
  ]

  tags = var.tags
}

resource "aws_eks_addon" "kube_proxy" {
  addon_name    = "kube-proxy"
  cluster_name  = var.cluster_name
  addon_version = var.kube_proxy_version

  depends_on = [
    var.depends_on_node_group,
    aws_eks_addon.vpc_cni
  ]

  tags = var.tags
}

resource "aws_eks_addon" "ebs_csi_driver" {
  addon_name               = "aws-ebs-csi-driver"
  cluster_name             = var.cluster_name
  addon_version            = var.ebs_csi_driver_version
  service_account_role_arn = aws_iam_role.ebs_csi_driver.arn

  depends_on = [var.depends_on_node_group]

  tags = var.tags
}