terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

locals {
  security_rules = {
    for item in flatten([
      for nsg_key, nsg in var.network_security_groups : [
        for rule_key, rule in nsg.security_rules : {
          key     = jsonencode([nsg_key, rule_key])
          nsg_key = nsg_key
          rule    = rule
        }
      ]
    ]) : item.key => item
  }

  routes = {
    for item in flatten([
      for table_key, table in var.route_tables : [
        for route_key, route in table.routes : {
          key       = jsonencode([table_key, route_key])
          table_key = table_key
          route     = route
        }
      ]
    ]) : item.key => item
  }

  subnets_with_nsg = {
    for subnet_key, subnet in var.subnets : subnet_key => subnet
    if subnet.network_security_group_key != null
  }

  subnets_with_route_table = {
    for subnet_key, subnet in var.subnets : subnet_key => subnet
    if subnet.route_table_key != null
  }

  nat_gateway_subnets = var.nat_gateway == null ? {} : {
    for subnet_key in var.nat_gateway.subnet_keys : subnet_key => subnet_key
  }
}

module "virtual_network" {
  source = "../../virtual-network-resource/v1"

  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = var.address_space
  dns_servers         = var.dns_servers
  tags                = var.tags
}

module "subnets" {
  source   = "../../subnet/v1"
  for_each = var.subnets

  name                 = each.key
  resource_group_name  = var.resource_group_name
  virtual_network_name = module.virtual_network.name
  address_prefixes     = each.value.address_prefixes
  delegation           = each.value.delegation
}

module "network_security_groups" {
  source   = "../../network-security-group/v1"
  for_each = var.network_security_groups

  name                = each.value.name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

module "network_security_rules" {
  source   = "../../network-security-rule/v1"
  for_each = local.security_rules

  name                         = each.value.rule.name
  resource_group_name          = var.resource_group_name
  network_security_group_name  = module.network_security_groups[each.value.nsg_key].name
  priority                     = each.value.rule.priority
  direction                    = each.value.rule.direction
  access                       = each.value.rule.access
  protocol                     = each.value.rule.protocol
  source_port_ranges           = each.value.rule.source_port_ranges
  destination_port_ranges      = each.value.rule.destination_port_ranges
  source_address_prefixes      = each.value.rule.source_address_prefixes
  destination_address_prefixes = each.value.rule.destination_address_prefixes
}

module "subnet_network_security_group_associations" {
  source   = "../../subnet-network-security-group-association/v1"
  for_each = local.subnets_with_nsg

  subnet_id                 = module.subnets[each.key].id
  network_security_group_id = module.network_security_groups[each.value.network_security_group_key].id

  depends_on = [module.network_security_rules]
}

module "route_tables" {
  source   = "../../route-table/v1"
  for_each = var.route_tables

  name                          = each.value.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  bgp_route_propagation_enabled = each.value.bgp_route_propagation_enabled
  tags                          = var.tags
}

module "routes" {
  source   = "../../route/v1"
  for_each = local.routes

  name                   = each.value.route.name
  resource_group_name    = var.resource_group_name
  route_table_name       = module.route_tables[each.value.table_key].name
  address_prefix         = each.value.route.address_prefix
  next_hop_type          = each.value.route.next_hop_type
  next_hop_in_ip_address = each.value.route.next_hop_in_ip_address
}

module "subnet_route_table_associations" {
  source   = "../../subnet-route-table-association/v1"
  for_each = local.subnets_with_route_table

  subnet_id      = module.subnets[each.key].id
  route_table_id = module.route_tables[each.value.route_table_key].id

  depends_on = [module.routes]
}

module "nat_gateway" {
  source = "../../nat-gateway/v1"
  count  = var.nat_gateway == null ? 0 : 1

  name                    = var.nat_gateway.name
  location                = var.location
  resource_group_name     = var.resource_group_name
  idle_timeout_in_minutes = var.nat_gateway.idle_timeout_in_minutes
  zones                   = var.nat_gateway.zones
  tags                    = var.tags
}

module "nat_public_ip" {
  source = "../../public-ip/v1"
  count  = var.nat_gateway == null ? 0 : 1

  name                = var.nat_gateway.public_ip_name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.nat_gateway.zones
  tags                = var.tags
}

module "nat_gateway_public_ip_association" {
  source = "../../nat-gateway-public-ip-association/v1"
  count  = var.nat_gateway == null ? 0 : 1

  nat_gateway_id       = module.nat_gateway[0].id
  public_ip_address_id = module.nat_public_ip[0].id
}

module "subnet_nat_gateway_associations" {
  source   = "../../subnet-nat-gateway-association/v1"
  for_each = local.nat_gateway_subnets

  subnet_id      = module.subnets[each.key].id
  nat_gateway_id = module.nat_gateway[0].id

  depends_on = [module.nat_gateway_public_ip_association]
}
