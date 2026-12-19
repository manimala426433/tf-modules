variable "name" {
  description = "Name of the Private Endpoint and its service connection."
  type        = string
}

variable "location" {
  description = "Azure region for the Private Endpoint."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group for the Private Endpoint."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet where the Private Endpoint network interface is created."
  type        = string
}

variable "private_connection_resource_id" {
  description = "Resource ID of the Private Link target."
  type        = string
}

variable "subresource_names" {
  description = "Private Link subresource group names supported by the target resource."
  type        = list(string)

  validation {
    condition     = length(var.subresource_names) > 0
    error_message = "subresource_names must contain at least one supported subresource."
  }
}

variable "private_dns_zone_ids" {
  description = "Optional IDs of Private DNS zones to associate with this endpoint."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to the Private Endpoint."
  type        = map(string)
  default     = {}
}
