terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

module "azurerm_resource_group" {
  source = "../../modules/azurerm_resource_group"

  name     = "${var.name_prefix}-rg"
  location = var.location
  tags     = var.tags
}

module "azurerm_virtual_network" {
  source = "../../modules/azurerm_virtual_network"

  name_prefix              = var.name_prefix
  location                 = module.azurerm_resource_group.location
  resource_group_name      = module.azurerm_resource_group.name
  address_space            = var.address_space
  subnet_prefixes          = var.subnet_prefixes
  enable_vpn_gateway       = var.enable_vpn_gateway
  enable_private_endpoints = var.enable_storage_private_endpoint
  tags                     = var.tags
}

module "azurerm_network_security_group" {
  source = "../../modules/azurerm_network_security_group"

  name_prefix         = var.name_prefix
  location            = module.azurerm_resource_group.location
  resource_group_name = module.azurerm_resource_group.name
  workload_subnet_ids = {
    frontend = module.azurerm_virtual_network.subnet_ids["frontend"]
    backend  = module.azurerm_virtual_network.subnet_ids["backend"]
    database = module.azurerm_virtual_network.subnet_ids["database"]
  }
  subnet_prefixes = {
    frontend = var.subnet_prefixes.frontend
    backend  = var.subnet_prefixes.backend
    database = var.subnet_prefixes.database
    bastion  = var.subnet_prefixes.bastion
    appgw    = var.subnet_prefixes.appgw
  }
  tags = var.tags
}

module "azurerm_firewall" {
  source = "../../modules/azurerm_firewall"

  name_prefix         = var.name_prefix
  location            = module.azurerm_resource_group.location
  resource_group_name = module.azurerm_resource_group.name
  firewall_subnet_id  = module.azurerm_virtual_network.subnet_ids["firewall"]
  vnet_address_space  = var.address_space
  tags                = var.tags
}

module "azurerm_bastion_host" {
  source = "../../modules/azurerm_bastion_host"

  name_prefix         = var.name_prefix
  location            = module.azurerm_resource_group.location
  resource_group_name = module.azurerm_resource_group.name
  bastion_subnet_id   = module.azurerm_virtual_network.subnet_ids["bastion"]
  tags                = var.tags
}

module "azurerm_virtual_network_gateway" {
  count  = var.enable_vpn_gateway ? 1 : 0
  source = "../../modules/azurerm_virtual_network_gateway"

  name_prefix         = var.name_prefix
  location            = module.azurerm_resource_group.location
  resource_group_name = module.azurerm_resource_group.name
  gateway_subnet_id   = module.azurerm_virtual_network.subnet_ids["gateway"]
  tags                = var.tags
}

module "azurerm_lb" {
  source = "../../modules/azurerm_lb"

  name_prefix         = var.name_prefix
  location            = module.azurerm_resource_group.location
  resource_group_name = module.azurerm_resource_group.name
  backend_subnet_id   = module.azurerm_virtual_network.subnet_ids["backend"]
  tags                = var.tags
}

module "azurerm_linux_virtual_machine" {
  source = "../../modules/azurerm_linux_virtual_machine"

  name_prefix         = var.name_prefix
  location            = module.azurerm_resource_group.location
  resource_group_name = module.azurerm_resource_group.name
  workload_subnet_ids = {
    frontend = module.azurerm_virtual_network.subnet_ids["frontend"]
    backend  = module.azurerm_virtual_network.subnet_ids["backend"]
    database = module.azurerm_virtual_network.subnet_ids["database"]
  }
  internal_lb_backend_pool_id = module.azurerm_lb.backend_address_pool_id
  vm_sizes                    = var.vm_sizes
  admin_username              = var.admin_username
  admin_password              = var.admin_password
  tags                        = var.tags
}

module "azurerm_application_gateway" {
  source = "../../modules/azurerm_application_gateway"

  name_prefix             = var.name_prefix
  location                = module.azurerm_resource_group.location
  resource_group_name     = module.azurerm_resource_group.name
  appgw_subnet_id         = module.azurerm_virtual_network.subnet_ids["appgw"]
  frontend_vm_private_ips = module.azurerm_linux_virtual_machine.frontend_vm_private_ips
  waf_mode                = var.waf_mode
  capacity                = var.appgw_capacity
  tags                    = var.tags
}

module "azurerm_key_vault" {
  source = "../../modules/azurerm_key_vault"

  name_prefix         = var.name_prefix
  unique_suffix       = var.unique_suffix
  location            = module.azurerm_resource_group.location
  resource_group_name = module.azurerm_resource_group.name
  tags                = var.tags
}

module "azurerm_storage_account" {
  count  = var.enable_storage_private_endpoint ? 1 : 0
  source = "../../modules/azurerm_storage_account"

  name_prefix                = var.name_prefix
  unique_suffix              = var.unique_suffix
  location                   = module.azurerm_resource_group.location
  resource_group_name        = module.azurerm_resource_group.name
  vnet_id                    = module.azurerm_virtual_network.vnet_id
  private_endpoint_subnet_id = module.azurerm_virtual_network.subnet_ids["private_endpoint"]
  tags                       = var.tags
}
