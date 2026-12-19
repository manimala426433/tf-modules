variable "name" {
  description = "Name of the virtual machine."
  type        = string
}

variable "network_interface_name" {
  description = "Optional network interface name. Defaults to <name>-nic."
  type        = string
  default     = null
  nullable    = true
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "location" {
  description = "Azure region for the virtual machine and network interface."
  type        = string
}

variable "subnet_id" {
  description = "Subnet resource ID, typically selected from the virtual-network module's subnet_ids output."
  type        = string
}

variable "admin_source_address_prefixes" {
  description = "Source CIDRs or service tags allowed to reach the VM administration port. Defaults to the virtual network only."
  type        = list(string)
  default     = ["VirtualNetwork"]

  validation {
    condition     = length(var.admin_source_address_prefixes) > 0 && alltrue([for prefix in var.admin_source_address_prefixes : trimspace(prefix) != ""])
    error_message = "admin_source_address_prefixes must contain at least one non-empty CIDR or service tag."
  }
}

variable "os_type" {
  description = "Operating system type. Defaults to Linux."
  type        = string
  default     = "Linux"

  validation {
    condition     = contains(["Linux", "Windows"], var.os_type)
    error_message = "os_type must be Linux or Windows."
  }
}

variable "size" {
  description = "Azure VM size. Defaults to Standard_B2s."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Local administrator username. Defaults to azureuser."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "Optional SSH public key for Linux VMs. Set this, linux_admin_password, or both."
  type        = string
  default     = null
  nullable    = true
}

variable "linux_admin_password" {
  description = "Optional administrator password for Linux VMs. Supply through a secure input such as a secret variable."
  type        = string
  default     = null
  nullable    = true
  sensitive   = true

  validation {
    condition     = var.linux_admin_password == null || trimspace(var.linux_admin_password) != ""
    error_message = "linux_admin_password must not be empty when provided."
  }
}

variable "windows_admin_password" {
  description = "Administrator password for Windows VMs. Supply through a secure input such as a secret variable."
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
}

variable "image" {
  description = "Optional Azure Marketplace image reference. Defaults to Ubuntu 24.04 LTS for Linux or Windows Server 2022 for Windows."
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default  = null
  nullable = true
}

variable "computer_name" {
  description = "Optional guest operating system computer name. Defaults to the VM name when omitted."
  type        = string
  default     = null
  nullable    = true
}

variable "availability_zone" {
  description = "Optional Availability Zone for the VM."
  type        = string
  default     = null
  nullable    = true
}

variable "os_disk_caching" {
  description = "OS disk caching mode."
  type        = string
  default     = "ReadWrite"

  validation {
    condition     = contains(["None", "ReadOnly", "ReadWrite"], var.os_disk_caching)
    error_message = "os_disk_caching must be None, ReadOnly, or ReadWrite."
  }
}

variable "os_disk_storage_account_type" {
  description = "Managed OS disk storage account type."
  type        = string
  default     = "StandardSSD_LRS"
}

variable "os_disk_size_gb" {
  description = "Optional OS disk size in GiB. If null, Azure uses the image default."
  type        = number
  default     = null
  nullable    = true
}

variable "windows_patch_mode" {
  description = "Patch mode for Windows VMs."
  type        = string
  default     = "AutomaticByOS"

  validation {
    condition     = contains(["AutomaticByOS", "AutomaticByPlatform", "Manual"], var.windows_patch_mode)
    error_message = "windows_patch_mode must be AutomaticByOS, AutomaticByPlatform, or Manual."
  }
}

variable "private_ip_address_allocation" {
  description = "Private IP allocation mode for the VM network interface."
  type        = string
  default     = "Dynamic"

  validation {
    condition     = contains(["Dynamic", "Static"], var.private_ip_address_allocation)
    error_message = "private_ip_address_allocation must be Dynamic or Static."
  }
}

variable "private_ip_address" {
  description = "Private IPv4 address to use when private_ip_address_allocation is Static."
  type        = string
  default     = null
  nullable    = true
}

variable "enable_accelerated_networking" {
  description = "Enable accelerated networking on the VM network interface."
  type        = bool
  default     = false
}

variable "public_ip" {
  description = "Optional Standard static public IP configuration. Omit to keep the VM private."
  type = object({
    name  = string
    zones = optional(list(string))
  })
  default  = null
  nullable = true
}

variable "identity" {
  description = "Optional managed identity configuration."
  type = object({
    type         = string
    identity_ids = optional(list(string), [])
  })
  default  = null
  nullable = true
}

variable "boot_diagnostics_storage_account_uri" {
  description = "Optional storage account URI for boot diagnostics. Omit to use Azure-managed boot diagnostics."
  type        = string
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Tags applied to the VM, network interface, and optional public IP."
  type        = map(string)
  default     = {}
}
