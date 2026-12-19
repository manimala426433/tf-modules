terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

module "network_security_group" {
  source = "../../network-security-group/v1"

  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

module "allow_admin_access" {
  source = "../../network-security-rule/v1"

  name                         = "allow-admin-access"
  resource_group_name          = var.resource_group_name
  network_security_group_name  = module.network_security_group.name
  priority                     = 1000
  direction                    = "Inbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_ranges           = ["*"]
  destination_port_ranges      = [var.os_type == "Linux" ? "22" : "3389"]
  source_address_prefixes      = var.admin_source_address_prefixes
  destination_address_prefixes = ["*"]
}

module "deny_other_admin_access" {
  source = "../../network-security-rule/v1"

  name                         = "deny-other-admin-access"
  resource_group_name          = var.resource_group_name
  network_security_group_name  = module.network_security_group.name
  priority                     = 1001
  direction                    = "Inbound"
  access                       = "Deny"
  protocol                     = "Tcp"
  source_port_ranges           = ["*"]
  destination_port_ranges      = [var.os_type == "Linux" ? "22" : "3389"]
  source_address_prefixes      = ["*"]
  destination_address_prefixes = ["*"]
}

resource "azurerm_network_interface_security_group_association" "this" {
  network_interface_id      = var.network_interface_id
  network_security_group_id = module.network_security_group.id

  depends_on = [
    module.allow_admin_access,
    module.deny_other_admin_access,
  ]
}
