terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

resource "azurerm_windows_web_app" "this" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  service_plan_id               = var.service_plan_id
  https_only                    = var.https_only
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags

  site_config {
    minimum_tls_version = var.minimum_tls_version
    ftps_state          = var.ftps_state
  }
}

module "private_endpoints" {
  source   = "../../private-endpoint/v1"
  for_each = var.private_endpoints

  name                           = each.key
  location                       = var.location
  resource_group_name            = var.resource_group_name
  subnet_id                      = each.value.subnet_id
  private_connection_resource_id = azurerm_windows_web_app.this.id
  subresource_names              = ["sites"]
  private_dns_zone_ids           = each.value.private_dns_zone_ids
  tags                           = var.tags
}
