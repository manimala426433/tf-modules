output "id" {
  description = "Resource ID of the NAT Gateway."
  value       = azurerm_nat_gateway.this.id
}

output "name" {
  description = "Name of the NAT Gateway."
  value       = azurerm_nat_gateway.this.name
}
