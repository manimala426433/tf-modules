terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

locals {
  image = var.image != null ? var.image : (
    var.os_type == "Linux" ? {
      publisher = "Canonical"
      offer     = "ubuntu-24_04-lts"
      sku       = "server"
      version   = "latest"
      } : {
      publisher = "MicrosoftWindowsServer"
      offer     = "WindowsServer"
      sku       = "2022-datacenter-azure-edition"
      version   = "latest"
    }
  )
}

module "public_ip" {
  source = "../../public-ip/v1"
  count  = var.public_ip == null ? 0 : 1

  name                = var.public_ip.name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.public_ip.zones
  tags                = var.tags
}

module "network_security_group" {
  source = "../../virtual-machine-network-security-group/v1"

  name                          = "${var.name}-nsg"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  network_interface_id          = azurerm_network_interface.this.id
  os_type                       = var.os_type
  admin_source_address_prefixes = var.admin_source_address_prefixes
  tags                          = var.tags
}

resource "azurerm_network_interface" "this" {
  name                           = coalesce(var.network_interface_name, "${var.name}-nic")
  location                       = var.location
  resource_group_name            = var.resource_group_name
  accelerated_networking_enabled = var.enable_accelerated_networking
  tags                           = var.tags

  ip_configuration {
    name                          = "primary"
    primary                       = true
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = var.private_ip_address_allocation
    private_ip_address            = var.private_ip_address_allocation == "Static" ? var.private_ip_address : null
    public_ip_address_id          = try(module.public_ip[0].id, null)
  }

  lifecycle {
    precondition {
      condition     = var.private_ip_address_allocation != "Static" || var.private_ip_address != null
      error_message = "private_ip_address is required when private_ip_address_allocation is Static."
    }
  }
}

resource "azurerm_linux_virtual_machine" "this" {
  count = var.os_type == "Linux" ? 1 : 0

  name                            = var.name
  computer_name                   = var.computer_name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.size
  zone                            = var.availability_zone
  admin_username                  = var.admin_username
  admin_password                  = var.linux_admin_password
  disable_password_authentication = var.linux_admin_password == null
  network_interface_ids           = [azurerm_network_interface.this.id]
  tags                            = var.tags

  source_image_reference {
    publisher = local.image.publisher
    offer     = local.image.offer
    sku       = local.image.sku
    version   = local.image.version
  }

  os_disk {
    caching              = var.os_disk_caching
    storage_account_type = var.os_disk_storage_account_type
    disk_size_gb         = var.os_disk_size_gb
  }

  dynamic "admin_ssh_key" {
    for_each = var.admin_ssh_public_key == null || trimspace(var.admin_ssh_public_key) == "" ? [] : [var.admin_ssh_public_key]

    content {
      username   = var.admin_username
      public_key = admin_ssh_key.value
    }
  }

  dynamic "identity" {
    for_each = var.identity == null ? [] : [var.identity]

    content {
      type         = identity.value.type
      identity_ids = identity.value.identity_ids
    }
  }

  dynamic "boot_diagnostics" {
    for_each = var.boot_diagnostics_storage_account_uri == null ? [] : [var.boot_diagnostics_storage_account_uri]

    content {
      storage_account_uri = boot_diagnostics.value
    }
  }

  lifecycle {
    precondition {
      condition = (var.admin_ssh_public_key != null && trimspace(var.admin_ssh_public_key) != "") || (
        var.linux_admin_password != null && trimspace(var.linux_admin_password) != ""
      )
      error_message = "Set admin_ssh_public_key or linux_admin_password for Linux virtual machines."
    }
  }
}

resource "azurerm_windows_virtual_machine" "this" {
  count = var.os_type == "Windows" ? 1 : 0

  name                  = var.name
  computer_name         = var.computer_name
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.size
  zone                  = var.availability_zone
  admin_username        = var.admin_username
  admin_password        = var.windows_admin_password
  network_interface_ids = [azurerm_network_interface.this.id]
  patch_mode            = var.windows_patch_mode
  tags                  = var.tags

  source_image_reference {
    publisher = local.image.publisher
    offer     = local.image.offer
    sku       = local.image.sku
    version   = local.image.version
  }

  os_disk {
    caching              = var.os_disk_caching
    storage_account_type = var.os_disk_storage_account_type
    disk_size_gb         = var.os_disk_size_gb
  }

  dynamic "identity" {
    for_each = var.identity == null ? [] : [var.identity]

    content {
      type         = identity.value.type
      identity_ids = identity.value.identity_ids
    }
  }

  dynamic "boot_diagnostics" {
    for_each = var.boot_diagnostics_storage_account_uri == null ? [] : [var.boot_diagnostics_storage_account_uri]

    content {
      storage_account_uri = boot_diagnostics.value
    }
  }

  lifecycle {
    precondition {
      condition     = var.windows_admin_password != null && trimspace(var.windows_admin_password) != ""
      error_message = "windows_admin_password is required for Windows virtual machines."
    }
  }
}
