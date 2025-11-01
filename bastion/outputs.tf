output "bastion_public_ip" {
  description = "Bastion instance public IP"
  value       = aws_instance.bastion.public_ip
}

output "bastion_security_group_id" {
  description = "Bastion security group ID"
  value       = aws_security_group.bastion.id
}

output "key_name" {
  description = "Key pair name"
  value       = aws_key_pair.deployer.key_name
}