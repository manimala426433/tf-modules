# Virtual Machine

Creates one Azure Linux or Windows virtual machine, its network interface, and an optional Standard static public IP. Pass a subnet ID from the [`virtual-network/v1` module](../../virtual-network/v1) to attach the VM to a subnet. The VNet module configures its subnet, NSG, route table, NAT Gateway, and associations as requested.

Defaults are Linux, `Standard_B2s`, the `azureuser` administrator, and an OS image selected for the chosen OS (Ubuntu 24.04 LTS for Linux or Windows Server 2022 for Windows). The VM name, resource group, location, subnet ID, and an authentication credential remain required because they depend on your environment or access requirements.

Use Terraform `for_each` over a map to create multiple VMs with different operating systems, sizes, images, subnets, or other settings:

```hcl
module "network" {
  source              = "./virtual-network/v1"
  name                = "vnet-workload-dev"
  resource_group_name = "rg-workload-dev"
  location            = "eastus"
  address_space       = ["10.20.0.0/16"]

  subnets = {
    app = {
      address_prefixes = ["10.20.1.0/24"]
    }
    admin = {
      address_prefixes = ["10.20.2.0/24"]
    }
  }
}

variable "linux_admin_ssh_public_key" {
  description = "SSH public key used by Linux VMs."
  type        = string
}

variable "windows_admin_passwords" {
  description = "Windows administrator passwords keyed by VM map key."
  type        = map(string)
  sensitive   = true
}

locals {
  virtual_machines = {
    app_linux = {
      name           = "vm-app-linux"
      os_type        = "Linux"
      size           = "Standard_B2s"
      admin_username = "azureuser"
      subnet_key     = "app"
      image = {
        publisher = "Canonical"
        offer     = "ubuntu-24_04-lts"
        sku       = "server"
        version   = "latest"
      }
    }
    admin_windows = {
      name           = "vm-admin-win"
      os_type        = "Windows"
      size           = "Standard_D2s_v5"
      admin_username = "azureadmin"
      subnet_key     = "admin"
      image = {
        publisher = "MicrosoftWindowsServer"
        offer     = "WindowsServer"
        sku       = "2022-datacenter-azure-edition"
        version   = "latest"
      }
    }
  }
}

module "virtual_machines" {
  source   = "./virtual-machine/v1"
  for_each = local.virtual_machines

  name                = each.value.name
  resource_group_name = "rg-workload-dev"
  location            = "eastus"
  subnet_id           = module.network.subnet_ids[each.value.subnet_key]
  os_type             = each.value.os_type
  size                = each.value.size
  admin_username      = each.value.admin_username
  image               = each.value.image

  admin_ssh_public_key = each.value.os_type == "Linux" ? var.linux_admin_ssh_public_key : null
  windows_admin_password = each.value.os_type == "Windows" ? (
    lookup(var.windows_admin_passwords, each.key, null)
  ) : null

  tags = {
    environment = "dev"
  }
}
```

Keep the sensitive password map in a secure Terraform input source rather than committing values in `.tf` or `.tfvars` files, and protect the Terraform state that stores the password. Linux VMs use SSH-key authentication only. Public IPs are disabled unless a `public_ip` object is supplied. Configure NSGs, routes, and NAT as needed through the VNet module; see its [`usage guide`](../../virtual-network/v1/README.md) for all dependency options.

## Inputs

| Name | Description |
| --- | --- |
| `name`, `resource_group_name`, `location` | VM and resource group identity and region |
| `subnet_id` | ID of the subnet to attach the NIC to |
| `os_type`, `size`, `image` | Guest OS, Azure VM size, and image reference |
| `admin_username` | Local guest administrator |
| `admin_ssh_public_key` | Required for Linux; password authentication is disabled |
| `windows_admin_password` | Required for Windows; sensitive input |
| `public_ip` | Optional Standard static public IP; omitted by default |
| `identity` | Optional system-assigned or user-assigned managed identity |
| `tags` | Tags applied to created resources |

See [`variables.tf`](./variables.tf) for the complete input schema.

## Outputs

The module exposes VM ID and name, NIC ID, private IP, and optional public IP ID/address.
