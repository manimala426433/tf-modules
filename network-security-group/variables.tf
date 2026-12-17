variable "name" {
  description = "Name of the Network Security Group."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "location" {
  description = "Azure region for the Network Security Group."
  type        = string
}

variable "tags" {
  description = "Tags to apply to the Network Security Group."
  type        = map(string)
  default     = {}
}
