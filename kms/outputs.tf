output "kms_key_arn" {
  description = "KMS key ARN"
  value       = aws_kms_key.eks.arn
}

output "kms_key_id" {
  description = "KMS key ID"
  value       = aws_kms_key.eks.key_id
}