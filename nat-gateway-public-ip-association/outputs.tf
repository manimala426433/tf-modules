output "id" {
  description = "Resource ID of the NAT Gateway / public IP association."
  value       = azurerm_nat_gateway_public_ip_association.this.id
}
