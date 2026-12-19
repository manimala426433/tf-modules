variable "name" {
  description = "Name of the Network Security Rule."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "network_security_group_name" {
  description = "Name of the existing Network Security Group."
  type        = string
}

variable "priority" {
  description = "Rule priority from 100 through 4096."
  type        = number

  validation {
    condition     = var.priority >= 100 && var.priority <= 4096 && floor(var.priority) == var.priority
    error_message = "priority must be a whole number between 100 and 4096."
  }
}

variable "direction" {
  description = "Traffic direction: Inbound or Outbound."
  type        = string

  validation {
    condition     = contains(["Inbound", "Outbound"], var.direction)
    error_message = "direction must be Inbound or Outbound."
  }
}

variable "access" {
  description = "Rule action: Allow or Deny."
  type        = string

  validation {
    condition     = contains(["Allow", "Deny"], var.access)
    error_message = "access must be Allow or Deny."
  }
}

variable "protocol" {
  description = "Network protocol: Tcp, Udp, Icmp, Esp, Ah, or *."
  type        = string

  validation {
    condition     = contains(["Tcp", "Udp", "Icmp", "Esp", "Ah", "*"], var.protocol)
    error_message = "protocol must be Tcp, Udp, Icmp, Esp, Ah, or *."
  }
}

variable "source_port_ranges" {
  description = "Source port ranges, such as [\"*\"] or [\"443\"]."
  type        = list(string)
}

variable "destination_port_ranges" {
  description = "Destination port ranges."
  type        = list(string)
}

variable "source_address_prefixes" {
  description = "Source address prefixes or Azure service tags."
  type        = list(string)
}

variable "destination_address_prefixes" {
  description = "Destination address prefixes or Azure service tags."
  type        = list(string)
}
