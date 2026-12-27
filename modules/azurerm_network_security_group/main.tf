terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

locals {
  workload_nsgs = {
    frontend = [
      {
        name                       = "AllowAppGatewayToFrontend"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["80", "443"]
        source_address_prefix      = var.subnet_prefixes.appgw
        destination_address_prefix = var.subnet_prefixes.frontend
      },
      {
        name                       = "AllowBastionSshRdp"
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["22", "3389"]
        source_address_prefix      = var.subnet_prefixes.bastion
        destination_address_prefix = var.subnet_prefixes.frontend
      }
    ]
    backend = [
      {
        name                       = "AllowFrontendTierInbound"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["8080", "8443"]
        source_address_prefix      = var.subnet_prefixes.frontend
        destination_address_prefix = var.subnet_prefixes.backend
      },
      {
        name                       = "AllowAzureLoadBalancerProbe"
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_ranges    = ["*"]
        source_address_prefix      = "AzureLoadBalancer"
        destination_address_prefix = "*"
      },
      {
        name                       = "AllowBastionAdminAccess"
        priority                   = 120
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["22", "3389"]
        source_address_prefix      = var.subnet_prefixes.bastion
        destination_address_prefix = var.subnet_prefixes.backend
      }
    ]
    database = [
      {
        name                       = "AllowBackendToDatabase"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["1433", "3306", "5432"]
        source_address_prefix      = var.subnet_prefixes.backend
        destination_address_prefix = var.subnet_prefixes.database
      },
      {
        name                       = "AllowBastionAdminAccess"
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["22", "3389"]
        source_address_prefix      = var.subnet_prefixes.bastion
        destination_address_prefix = var.subnet_prefixes.database
      }
    ]
  }
}

resource "azurerm_network_security_group" "this" {
  for_each = local.workload_nsgs

  name                = "${var.name_prefix}-${each.key}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  dynamic "security_rule" {
    for_each = each.value
    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_ranges    = security_rule.value.destination_port_ranges
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }

  security_rule {
    name                       = "DenyAllInboundCatchAll"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = local.workload_nsgs

  subnet_id                 = var.workload_subnet_ids[each.key]
  network_security_group_id = azurerm_network_security_group.this[each.key].id
}
