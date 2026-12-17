output "id" {
  description = "Resource ID of the public IP address."
  value       = azurerm_public_ip.this.id
}

output "ip_address" {
  description = "Allocated IP address."
  value       = azurerm_public_ip.this.ip_address
}
