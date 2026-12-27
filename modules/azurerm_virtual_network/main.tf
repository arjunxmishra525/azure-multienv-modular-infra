terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

resource "azurerm_virtual_network" "this" {
  name                = "${var.name_prefix}-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags
}

locals {
  base_subnets = {
    frontend = { name = "FrontendSubnet", prefix = var.subnet_prefixes.frontend }
    backend  = { name = "BackendSubnet", prefix = var.subnet_prefixes.backend }
    database = { name = "DatabaseSubnet", prefix = var.subnet_prefixes.database }
    bastion  = { name = "AzureBastionSubnet", prefix = var.subnet_prefixes.bastion }
    appgw    = { name = "AppGatewaySubnet", prefix = var.subnet_prefixes.appgw }
    firewall = { name = "AzureFirewallSubnet", prefix = var.subnet_prefixes.firewall }
  }
  optional_subnets = merge(
    var.enable_vpn_gateway ? { gateway = { name = "GatewaySubnet", prefix = var.subnet_prefixes.gateway } } : {},
    var.enable_private_endpoints ? { private_endpoint = { name = "PrivateEndpointSubnet", prefix = var.subnet_prefixes.private_endpoint } } : {}
  )
  all_subnets = merge(local.base_subnets, local.optional_subnets)
}

resource "azurerm_subnet" "this" {
  for_each = local.all_subnets

  name                 = each.value.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [each.value.prefix]
}
