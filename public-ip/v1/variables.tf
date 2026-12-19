variable "name" {
  description = "Name of the public IP address."
  type        = string
}

variable "location" {
  description = "Azure region for the public IP address."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "allocation_method" {
  description = "Public IP allocation method."
  type        = string
  default     = "Static"

  validation {
    condition     = contains(["Static", "Dynamic"], var.allocation_method)
    error_message = "allocation_method must be Static or Dynamic."
  }
}

variable "sku" {
  description = "Public IP SKU."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard"], var.sku)
    error_message = "sku must be Basic or Standard."
  }
}

variable "ip_version" {
  description = "IP version."
  type        = string
  default     = "IPv4"
}

variable "zones" {
  description = "Availability zones for the public IP, or null for Azure defaults."
  type        = list(string)
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Tags to apply to the public IP."
  type        = map(string)
  default     = {}
}
