output "id" {
  description = "Resource ID of the Private Endpoint."
  value       = azurerm_private_endpoint.this.id
}

output "name" {
  description = "Name of the Private Endpoint."
  value       = azurerm_private_endpoint.this.name
}
