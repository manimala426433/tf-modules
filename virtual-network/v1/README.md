# Virtual Network stack

Use this module to create a VNet and its configured dependencies together. It composes the individual service modules below and wires their IDs and names, so Terraform creates resources in dependency order. At least one subnet is required; NSGs, route tables, and NAT are created when configured.

```hcl
module "network" {
  source              = "./virtual-network/v1"
  name                = "vnet-workload-dev"
  resource_group_name = "rg-workload-dev"
  location            = "eastus"
  address_space       = ["10.20.0.0/16"]

  subnets = {
    app = {
      address_prefixes           = ["10.20.1.0/24"]
      network_security_group_key = "app"
      route_table_key            = "egress"
    }
    data = {
      address_prefixes           = ["10.20.2.0/24"]
      network_security_group_key = "data"
      route_table_key            = "egress"
    }
  }

  network_security_groups = {
    app = {
      name = "nsg-workload-app"
      security_rules = {
        allow_internal_https = {
          name                         = "allow-internal-https"
          priority                     = 100
          direction                    = "Inbound"
          access                       = "Allow"
          protocol                     = "Tcp"
          source_port_ranges           = ["*"]
          destination_port_ranges      = ["443"]
          source_address_prefixes      = ["VirtualNetwork"]
          destination_address_prefixes = ["*"]
        }
      }
    }
    data = {
      name           = "nsg-workload-data"
      security_rules = {}
    }
  }

  route_tables = {
    egress = {
      name                          = "rt-workload-egress"
      bgp_route_propagation_enabled = true
      routes = {
        default = {
          name                   = "default-to-internet"
          address_prefix         = "0.0.0.0/0"
          next_hop_type          = "Internet"
          next_hop_in_ip_address = null
        }
      }
    }
  }

  # Optional. NAT Gateway and its Standard public IP are billed Azure resources.
  # nat_gateway = {
  #   name                    = "nat-workload-dev"
  #   public_ip_name          = "pip-workload-nat"
  #   idle_timeout_in_minutes = 4
  #   subnet_keys             = ["app", "data"]
  # }

  tags = {
    environment = "dev"
  }
}
```

The `network_security_group_key` and `route_table_key` values link each subnet to entries in the corresponding maps. If `nat_gateway` is provided, the module also creates its public IP and associates the NAT Gateway with the listed subnet keys. NAT is omitted by default to avoid creating a billable gateway.

| Module folder | Azure resource |
| --- | --- |
| `virtual-network/v1` | Orchestrates the VNet and configured dependencies |
| `virtual-network-resource/v1` | Virtual Network resource |
| `subnet/v1` | Subnet, with optional service delegation |
| `network-security-group/v1` | Network Security Group |
| `network-security-rule/v1` | Network Security Rule |
| `subnet-network-security-group-association/v1` | Subnet / NSG association |
| `route-table/v1` | Route Table |
| `route/v1` | Route |
| `subnet-route-table-association/v1` | Subnet / route table association |
| `public-ip/v1` | Public IP |
| `nat-gateway/v1` | NAT Gateway |
| `nat-gateway-public-ip-association/v1` | NAT Gateway / public IP association |
| `subnet-nat-gateway-association/v1` | Subnet / NAT Gateway association |
| `private-endpoint/v1` | Private Endpoint for eligible Azure services |
