output "id" {
  description = "Resource ID of the virtual machine."
  value       = var.os_type == "Linux" ? azurerm_linux_virtual_machine.this[0].id : azurerm_windows_virtual_machine.this[0].id
}

output "name" {
  description = "Name of the virtual machine."
  value       = var.os_type == "Linux" ? azurerm_linux_virtual_machine.this[0].name : azurerm_windows_virtual_machine.this[0].name
}

output "network_interface_id" {
  description = "Resource ID of the virtual machine's network interface."
  value       = azurerm_network_interface.this.id
}

output "network_security_group_id" {
  description = "Resource ID of the Network Security Group attached to the VM's network interface."
  value       = module.network_security_group.id
}

output "private_ip_address" {
  description = "Private IPv4 address assigned to the VM network interface."
  value       = azurerm_network_interface.this.private_ip_address
}

output "public_ip_id" {
  description = "Public IP resource ID, or null when no public IP is configured."
  value       = try(module.public_ip[0].id, null)
}

output "public_ip_address" {
  description = "Public IPv4 address, or null when no public IP is configured."
  value       = try(module.public_ip[0].ip_address, null)
}
