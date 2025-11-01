variable "project_name" {
  description = "Project name for resource naming and tagging"
  type        = string
}

variable "deletion_window_in_days" {
  description = "Days to wait before deleting KMS key"
  type        = number
  default     = 20
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}