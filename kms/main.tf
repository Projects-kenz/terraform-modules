resource "aws_kms_key" "eks" {
  description             = "KMS key for EKS cluster secrets encryption"
  deletion_window_in_days = var.deletion_window_in_days
  enable_key_rotation     = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-eks-kms-key"
  })
}

resource "aws_kms_alias" "eks" {
  name          = "alias/${var.project_name}-eks-kms-key"
  target_key_id = aws_kms_key.eks.key_id
}