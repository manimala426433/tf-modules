# Private Endpoint

Creates a Private Endpoint for an Azure resource that supports Azure Private Link. Use the service-specific modules for Storage Accounts, Key Vaults, and App Services to create endpoints alongside those resources, or use this module directly for another supported target.

The target service must support the requested subresource. The endpoint subnet must be in a VNet reachable by clients. Supply Private DNS zone IDs to create a DNS zone group; the zones must already exist and be linked to the client VNet for private name resolution.

```hcl
module "storage" {
  source = "../storage-account/v1"

  name                = "stworkloaddev"
  resource_group_name = "rg-workload-dev"
  location            = "eastus"

  public_network_access_enabled = false
  private_endpoints = {
    blob = {
      subnet_id            = azurerm_subnet.private_endpoints.id
      subresource_names    = ["blob"]
      private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
    }
  }
}
```

For Key Vault and App Service, each map entry has `subnet_id` and optional `private_dns_zone_ids`; the module sets the target subresource to `vault` and `sites`, respectively. For example:

```hcl
module "vault" {
  source = "../key-vault/v1"

  name                = "kv-workload-dev"
  resource_group_name = "rg-workload-dev"
  location            = "eastus"
  tenant_id           = var.tenant_id

  public_network_access_enabled = false
  private_endpoints = {
    vault = {
      subnet_id            = azurerm_subnet.private_endpoints.id
      private_dns_zone_ids = [azurerm_private_dns_zone.key_vault.id]
    }
  }
}

module "app_service" {
  source = "../app-service/v1"

  name                          = "app-workload-dev"
  resource_group_name           = "rg-workload-dev"
  location                      = "eastus"
  service_plan_id               = azurerm_service_plan.this.id
  public_network_access_enabled = false

  private_endpoints = {
    app = {
      subnet_id            = azurerm_subnet.private_endpoints.id
      private_dns_zone_ids = [azurerm_private_dns_zone.app_service.id]
    }
  }
}
```

Service subresource names and typical Private DNS zones:

| Target | Subresource name | Private DNS zone |
| --- | --- | --- |
| Storage Account | `blob` | `privatelink.blob.core.windows.net` |
| Storage Account | `file` | `privatelink.file.core.windows.net` |
| Storage Account | `queue` | `privatelink.queue.core.windows.net` |
| Storage Account | `table` | `privatelink.table.core.windows.net` |
| Storage Account | `web` | `privatelink.web.core.windows.net` |
| Storage Account | `dfs` | `privatelink.dfs.core.windows.net` |
| Key Vault | `vault` | `privatelink.vaultcore.azure.net` |
| App Service | `sites` | `privatelink.azurewebsites.net` |

For Data Lake Storage Gen2 operations, configure both `dfs` and `blob` endpoints. Storage subresources need separate endpoint entries when they require different DNS zone groups. Confirm subresource names and DNS zones for the target service and cloud before deployment.

An App Service Service Plan is not a Private Link target; the App Service web app is. Virtual networks, subnets, VMs, NSGs, routes, public IPs, and NAT Gateways do not themselves use Private Endpoints. VM network access should use its private IP and subnet controls.
