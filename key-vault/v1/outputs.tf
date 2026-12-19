output "id" {
  description = "Resource ID of the Key Vault."
  value       = azurerm_key_vault.this.id
}

output "name" {
  description = "Name of the Key Vault."
  value       = azurerm_key_vault.this.name
}

output "vault_uri" {
  description = "URI of the Key Vault."
  value       = azurerm_key_vault.this.vault_uri
}

output "private_endpoint_ids" {
  description = "Private Endpoint IDs keyed by endpoint name."
  value       = { for name, endpoint in module.private_endpoints : name => endpoint.id }
}
