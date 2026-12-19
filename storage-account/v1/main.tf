terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

resource "azurerm_storage_account" "this" {
  name                            = var.name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = var.account_tier
  account_kind                    = var.account_kind
  account_replication_type        = var.account_replication_type
  min_tls_version                 = var.min_tls_version
  https_traffic_only_enabled      = var.https_traffic_only_enabled
  allow_nested_items_to_be_public = var.allow_nested_items_to_be_public
  public_network_access           = var.public_network_access_enabled ? "Enabled" : "Disabled"
  tags                            = var.tags
}

module "private_endpoints" {
  source   = "../../private-endpoint/v1"
  for_each = var.private_endpoints

  name                           = each.key
  location                       = var.location
  resource_group_name            = var.resource_group_name
  subnet_id                      = each.value.subnet_id
  private_connection_resource_id = azurerm_storage_account.this.id
  subresource_names              = each.value.subresource_names
  private_dns_zone_ids           = each.value.private_dns_zone_ids
  tags                           = var.tags
}
