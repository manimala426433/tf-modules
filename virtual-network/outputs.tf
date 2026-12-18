output "id" {
  description = "Resource ID of the virtual network."
  value       = module.virtual_network.id
}

output "name" {
  description = "Name of the virtual network."
  value       = module.virtual_network.name
}

output "subnet_ids" {
  description = "Subnet resource IDs keyed by subnet name."
  value       = { for key, subnet in module.subnets : key => subnet.id }
  depends_on = [
    module.subnet_network_security_group_associations,
    module.subnet_route_table_associations,
    module.subnet_nat_gateway_associations,
  ]
}

output "network_security_group_ids" {
  description = "Network Security Group resource IDs keyed by configuration key."
  value       = { for key, nsg in module.network_security_groups : key => nsg.id }
}

output "route_table_ids" {
  description = "Route table resource IDs keyed by configuration key."
  value       = { for key, table in module.route_tables : key => table.id }
}

output "nat_gateway_id" {
  description = "NAT Gateway resource ID, or null when NAT is not configured."
  value       = try(module.nat_gateway[0].id, null)
}

output "nat_public_ip_id" {
  description = "NAT public IP resource ID, or null when NAT is not configured."
  value       = try(module.nat_public_ip[0].id, null)
}

output "nat_public_ip_address" {
  description = "NAT public IPv4 address, or null when NAT is not configured."
  value       = try(module.nat_public_ip[0].ip_address, null)
}
