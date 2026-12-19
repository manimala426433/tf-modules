output "id" {
  description = "Resource ID of the subnet / NAT Gateway association."
  value       = azurerm_subnet_nat_gateway_association.this.id
}
