output "id" {
  description = "Resource ID of the VM's Network Security Group."
  value       = module.network_security_group.id
}

output "name" {
  description = "Name of the VM's Network Security Group."
  value       = module.network_security_group.name
}
