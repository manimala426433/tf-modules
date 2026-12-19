terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

locals {
  source_port_is_wildcard       = length(var.source_port_ranges) == 1 && var.source_port_ranges[0] == "*"
  destination_port_is_wildcard  = length(var.destination_port_ranges) == 1 && var.destination_port_ranges[0] == "*"
  source_address_is_single      = length(var.source_address_prefixes) == 1
  destination_address_is_single = length(var.destination_address_prefixes) == 1
}

resource "azurerm_network_security_rule" "this" {
  name                         = var.name
  priority                     = var.priority
  direction                    = var.direction
  access                       = var.access
  protocol                     = var.protocol
  source_port_range            = local.source_port_is_wildcard ? "*" : null
  source_port_ranges           = local.source_port_is_wildcard ? null : var.source_port_ranges
  destination_port_range       = local.destination_port_is_wildcard ? "*" : null
  destination_port_ranges      = local.destination_port_is_wildcard ? null : var.destination_port_ranges
  source_address_prefix        = local.source_address_is_single ? var.source_address_prefixes[0] : null
  source_address_prefixes      = local.source_address_is_single ? null : var.source_address_prefixes
  destination_address_prefix   = local.destination_address_is_single ? var.destination_address_prefixes[0] : null
  destination_address_prefixes = local.destination_address_is_single ? null : var.destination_address_prefixes
  resource_group_name          = var.resource_group_name
  network_security_group_name  = var.network_security_group_name
}
