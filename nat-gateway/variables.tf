variable "name" {
  description = "Name of the NAT Gateway."
  type        = string
}

variable "location" {
  description = "Azure region for the NAT Gateway."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "sku_name" {
  description = "NAT Gateway SKU."
  type        = string
  default     = "Standard"
}

variable "idle_timeout_in_minutes" {
  description = "TCP idle timeout from 4 through 120 minutes."
  type        = number
  default     = 4

  validation {
    condition     = var.idle_timeout_in_minutes >= 4 && var.idle_timeout_in_minutes <= 120 && floor(var.idle_timeout_in_minutes) == var.idle_timeout_in_minutes
    error_message = "idle_timeout_in_minutes must be a whole number between 4 and 120."
  }
}

variable "zones" {
  description = "Availability zones for the NAT Gateway, or null for Azure defaults."
  type        = list(string)
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Tags to apply to the NAT Gateway."
  type        = map(string)
  default     = {}
}
