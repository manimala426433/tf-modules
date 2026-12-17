variable "name" {
  description = "Name of the subnet."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "virtual_network_name" {
  description = "Name of the existing virtual network."
  type        = string
}

variable "address_prefixes" {
  description = "IPv4 address prefixes for the subnet."
  type        = list(string)

  validation {
    condition     = length(var.address_prefixes) > 0
    error_message = "address_prefixes must contain at least one address range."
  }
}

variable "delegation" {
  description = "Optional service delegation configuration."
  type = object({
    name         = string
    service_name = string
    actions      = list(string)
  })
  default  = null
  nullable = true
}
