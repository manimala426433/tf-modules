variable "name" {
  description = "Name of the virtual network."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "location" {
  description = "Azure region for the virtual network and dependent resources."
  type        = string
}

variable "address_space" {
  description = "Address ranges for the virtual network."
  type        = list(string)

  validation {
    condition     = length(var.address_space) > 0
    error_message = "address_space must contain at least one address range."
  }
}

variable "dns_servers" {
  description = "Custom DNS server IP addresses; an empty list uses Azure-provided DNS."
  type        = list(string)
  default     = []
}

variable "subnets" {
  description = "Subnets to create, keyed by subnet name. NSG and route table keys reference the maps below."
  type = map(object({
    address_prefixes = list(string)
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = list(string)
    }))
    network_security_group_key = optional(string)
    route_table_key            = optional(string)
  }))

  validation {
    condition     = length(var.subnets) > 0
    error_message = "Configure at least one subnet."
  }

  validation {
    condition     = alltrue([for subnet in values(var.subnets) : length(subnet.address_prefixes) > 0])
    error_message = "Every subnet must have at least one address prefix."
  }
}

variable "network_security_groups" {
  description = "Optional Network Security Groups keyed by identifiers referenced from subnets."
  type = map(object({
    name = string
    security_rules = map(object({
      name                         = string
      priority                     = number
      direction                    = string
      access                       = string
      protocol                     = string
      source_port_ranges           = list(string)
      destination_port_ranges      = list(string)
      source_address_prefixes      = list(string)
      destination_address_prefixes = list(string)
    }))
  }))
  default = {}
}

variable "route_tables" {
  description = "Optional route tables keyed by identifiers referenced from subnets."
  type = map(object({
    name                          = string
    bgp_route_propagation_enabled = optional(bool, true)
    routes = map(object({
      name                   = string
      address_prefix         = string
      next_hop_type          = string
      next_hop_in_ip_address = optional(string)
    }))
  }))
  default = {}
}

variable "nat_gateway" {
  description = "Optional NAT Gateway, Standard public IP, and subnet associations."
  type = object({
    name                    = string
    public_ip_name          = string
    idle_timeout_in_minutes = optional(number, 4)
    zones                   = optional(list(string))
    subnet_keys             = set(string)
  })
  default  = null
  nullable = true

  validation {
    condition     = var.nat_gateway == null ? true : (var.nat_gateway.idle_timeout_in_minutes >= 4 && var.nat_gateway.idle_timeout_in_minutes <= 120 && floor(var.nat_gateway.idle_timeout_in_minutes) == var.nat_gateway.idle_timeout_in_minutes)
    error_message = "nat_gateway.idle_timeout_in_minutes must be a whole number between 4 and 120."
  }

  validation {
    condition     = var.nat_gateway == null ? true : length(var.nat_gateway.subnet_keys) > 0
    error_message = "Configure at least one subnet key when enabling nat_gateway."
  }
}

variable "tags" {
  description = "Tags applied to the virtual network and dependent resources."
  type        = map(string)
  default     = {}
}
