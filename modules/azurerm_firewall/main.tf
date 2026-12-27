terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

resource "azurerm_public_ip" "this" {
  name                = "${var.name_prefix}-afw-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall_policy" "this" {
  name                     = "${var.name_prefix}-afw-policy"
  location                 = var.location
  resource_group_name      = var.resource_group_name
  sku                      = "Standard"
  threat_intelligence_mode = "Deny"
  tags                     = var.tags
}

resource "azurerm_firewall_policy_rule_collection_group" "egress" {
  name               = "${var.name_prefix}-egress-rcg"
  firewall_policy_id = azurerm_firewall_policy.this.id
  priority           = 200

  network_rule_collection {
    name     = "AllowTierDns"
    priority = 210
    action   = "Allow"

    rule {
      name                  = "AllowAzureDns"
      protocols             = ["UDP", "TCP"]
      source_addresses      = var.vnet_address_space
      destination_addresses = ["168.63.129.16"]
      destination_ports     = ["53"]
    }
  }

  application_rule_collection {
    name     = "AllowApprovedPackageUpdates"
    priority = 220
    action   = "Allow"

    rule {
      name              = "AllowUbuntuAndAzureUpdates"
      source_addresses  = var.vnet_address_space
      destination_fqdns = ["*.ubuntu.com", "*.microsoft.com", "*.windowsupdate.com"]
      protocols {
        type = "Https"
        port = 443
      }
    }
  }
}

resource "azurerm_firewall" "this" {
  name                = "${var.name_prefix}-afw"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"
  firewall_policy_id  = azurerm_firewall_policy.this.id
  tags                = var.tags

  ip_configuration {
    name                 = "configuration"
    subnet_id            = var.firewall_subnet_id
    public_ip_address_id = azurerm_public_ip.this.id
  }
}
