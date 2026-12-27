terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

locals {
  vm_instances = {
    frontend-1 = { tier = "frontend", subnet_id = var.workload_subnet_ids["frontend"], attach_ilb = false }
    frontend-2 = { tier = "frontend", subnet_id = var.workload_subnet_ids["frontend"], attach_ilb = false }
    backend-1  = { tier = "backend", subnet_id = var.workload_subnet_ids["backend"], attach_ilb = true }
    backend-2  = { tier = "backend", subnet_id = var.workload_subnet_ids["backend"], attach_ilb = true }
    database-1 = { tier = "database", subnet_id = var.workload_subnet_ids["database"], attach_ilb = false }
  }
}

resource "random_password" "vm_admin" {
  count = var.admin_password == null ? 1 : 0

  length           = 20
  special          = true
  override_special = "!@#%^&*()-_=+"
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
}

locals {
  effective_admin_password = coalesce(var.admin_password, try(random_password.vm_admin[0].result, null))
}

resource "azurerm_network_interface" "this" {
  for_each = local.vm_instances

  name                = "${var.name_prefix}-${each.key}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = merge(var.tags, { Tier = each.value.tier })

  ip_configuration {
    name                          = "internal"
    subnet_id                     = each.value.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_backend_address_pool_association" "ilb" {
  for_each = { for k, v in local.vm_instances : k => v if v.attach_ilb }

  network_interface_id    = azurerm_network_interface.this[each.key].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = var.internal_lb_backend_pool_id
}

resource "azurerm_linux_virtual_machine" "this" {
  for_each = local.vm_instances

  name                            = "${var.name_prefix}-${each.key}"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_sizes[each.value.tier]
  admin_username                  = var.admin_username
  admin_password                  = local.effective_admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.this[each.key].id]
  tags                            = merge(var.tags, { Tier = each.value.tier })

  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = each.value.tier == "database" ? "Premium_LRS" : "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  lifecycle {
    ignore_changes = [admin_password]
  }
}
