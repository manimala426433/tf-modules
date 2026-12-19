terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

resource "azurerm_key_vault" "this" {
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = var.tenant_id
  sku_name                      = var.sku_name
  rbac_authorization_enabled    = true
  soft_delete_retention_days    = var.soft_delete_retention_days
  purge_protection_enabled      = var.purge_protection_enabled
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags
}

module "private_endpoints" {
  source   = "../../private-endpoint/v1"
  for_each = var.private_endpoints

  name                           = each.key
  location                       = var.location
  resource_group_name            = var.resource_group_name
  subnet_id                      = each.value.subnet_id
  private_connection_resource_id = azurerm_key_vault.this.id
  subresource_names              = ["vault"]
  private_dns_zone_ids           = each.value.private_dns_zone_ids
  tags                           = var.tags
}
