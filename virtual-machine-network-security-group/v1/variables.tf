variable "name" {
  description = "Name of the VM's Network Security Group."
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

variable "network_interface_id" {
  description = "Resource ID of the network interface to associate with this NSG."
  type        = string
}

variable "os_type" {
  description = "VM operating system; determines whether to allow SSH or RDP."
  type        = string

  validation {
    condition     = contains(["Linux", "Windows"], var.os_type)
    error_message = "os_type must be Linux or Windows."
  }
}

variable "admin_source_address_prefixes" {
  description = "CIDRs or service tags allowed to reach SSH or RDP. Defaults to the virtual network only."
  type        = list(string)
  default     = ["VirtualNetwork"]

  validation {
    condition     = length(var.admin_source_address_prefixes) > 0 && alltrue([for prefix in var.admin_source_address_prefixes : trimspace(prefix) != ""])
    error_message = "admin_source_address_prefixes must contain at least one non-empty CIDR or service tag."
  }
}

variable "tags" {
  description = "Tags to apply to the Network Security Group."
  type        = map(string)
  default     = {}
}
