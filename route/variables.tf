variable "name" {
  description = "Name of the route."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "route_table_name" {
  description = "Name of the existing route table."
  type        = string
}

variable "address_prefix" {
  description = "Destination CIDR or service tag for the route."
  type        = string
}

variable "next_hop_type" {
  description = "Next hop type for the route."
  type        = string

  validation {
    condition     = contains(["VirtualNetworkGateway", "VnetLocal", "Internet", "VirtualAppliance", "None"], var.next_hop_type)
    error_message = "next_hop_type must be VirtualNetworkGateway, VnetLocal, Internet, VirtualAppliance, or None."
  }
}

variable "next_hop_in_ip_address" {
  description = "Next-hop IP address, required for VirtualAppliance routes."
  type        = string
  default     = null
  nullable    = true
}
