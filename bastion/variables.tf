variable "project_name" {
  description = "Project name for resource naming and tagging"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where bastion will be deployed"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs"
  type        = list(string)
}

variable "ami_id" {
  description = "AMI ID for bastion instance"
  type        = string
  default     = "ami-0cfde0ea8edd312d4"
}

variable "instance_type" {
  description = "Instance type for bastion"
  type        = string
  default     = "t3.small"
}

variable "public_key_path" {
  description = "Path to public key file"
  type        = string
  default     = "./keys/id_ed25519.pub"
}

variable "user_data_path" {
  description = "Path to user data script"
  type        = string
  default     = "./scripts/bastion.sh"
}

variable "my_ip" {
  description = "Your IP address for SSH access"
  type        = string
  default     = "43.229.91.242/32"
}

variable "vpc_dependencies" {
  description = "VPC resources to depend on"
  type        = any
  default     = []
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}