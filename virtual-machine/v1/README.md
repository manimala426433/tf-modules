# Virtual Machine

Creates one Azure Linux or Windows virtual machine, its network interface, a Network Security Group (NSG) attached to that interface, and an optional Standard static public IP. The NSG is managed by the [`virtual-machine-network-security-group/v1` module](../../virtual-machine-network-security-group/v1). Pass a subnet ID from the [`virtual-network/v1` module](../../virtual-network/v1) to attach the VM to a subnet. The VM NSG allows SSH (Linux) or RDP (Windows) from `admin_source_address_prefixes` and denies the admin port from other sources. The input defaults to `VirtualNetwork`. For access from outside the VNet, set it to your trusted client IP/CIDR (for example, your public IP with a `/32` mask). Avoid allowing `*`. Any NSG also attached to the subnet must independently allow the same traffic.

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
  description = "Optional SSH public key used by Linux VMs."
  type        = string
  default     = null
  nullable    = true
}

variable "windows_admin_passwords" {
  description = "Windows administrator passwords keyed by VM map key."
  type        = map(string)
  sensitive   = true
}

variable "linux_admin_passwords" {
  description = "Optional Linux administrator passwords keyed by VM map key."
  type        = map(string)
  sensitive   = true
  default     = {}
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
  admin_source_address_prefixes = ["VirtualNetwork"]

  admin_ssh_public_key = each.value.os_type == "Linux" ? var.linux_admin_ssh_public_key : null
  linux_admin_password = each.value.os_type == "Linux" ? (
    lookup(var.linux_admin_passwords, each.key, null)
  ) : null
  windows_admin_password = each.value.os_type == "Windows" ? (
    lookup(var.windows_admin_passwords, each.key, null)
  ) : null

  tags = {
    environment = "dev"
  }
}
```

Keep sensitive password maps in a secure Terraform input source rather than committing values in `.tf` or `.tfvars` files, and protect the Terraform state that stores the password. Linux VMs accept an SSH key, a password, or both; SSH-key authentication remains enabled by default when no Linux password is supplied. Public IPs are disabled unless a `public_ip` object is supplied. The VM NSG is separate from any NSG on the subnet, so both must permit the connection. See the [`virtual-network/v1` usage guide](../../virtual-network/v1/README.md) for subnet NSG configuration.

## Inputs

| Name | Description |
| --- | --- |
| `name`, `resource_group_name`, `location` | VM and resource group identity and region |
| `subnet_id` | ID of the subnet to attach the NIC to |
| `admin_source_address_prefixes` | Sources allowed to connect to SSH (Linux) or RDP (Windows); defaults to `VirtualNetwork` |
| `os_type`, `size`, `image` | Guest OS, Azure VM size, and image reference |
| `admin_username` | Local guest administrator |
| `admin_ssh_public_key` | Optional Linux SSH key; required if no Linux password is supplied |
| `linux_admin_password` | Optional sensitive Linux administrator password; enables password authentication |
| `windows_admin_password` | Required for Windows; sensitive input |
| `public_ip` | Optional Standard static public IP; omitted by default |
| `identity` | Optional system-assigned or user-assigned managed identity |
| `tags` | Tags applied to created resources |

See [`variables.tf`](./variables.tf) for the complete input schema.

## Outputs

The module exposes VM ID and name, NIC ID, NSG ID, private IP, and optional public IP ID/address.
