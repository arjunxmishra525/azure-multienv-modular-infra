terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

module "global_tags" {
  source = "../../modules/azurerm_tags"

  environment         = var.environment
  project             = var.governance_tags.project
  owner               = var.governance_tags.owner
  cost_center         = var.governance_tags.cost_center
  managed_by          = var.governance_tags.managed_by
  data_classification = var.governance_tags.data_classification
  region_role         = "global"
  extra_tags          = var.extra_tags
}

module "regional_tags" {
  for_each = var.regions
  source   = "../../modules/azurerm_tags"

  environment         = var.environment
  project             = var.governance_tags.project
  owner               = var.governance_tags.owner
  cost_center         = var.governance_tags.cost_center
  managed_by          = var.governance_tags.managed_by
  data_classification = var.governance_tags.data_classification
  region_role         = each.key
  extra_tags          = var.extra_tags
}

module "global_edge_rg" {
  source = "../../modules/azurerm_resource_group"

  name     = "${var.environment}-global-edge-rg"
  location = "centralindia"
  tags     = module.global_tags.tags
}

module "azurerm_policy_assignment" {
  source = "../../modules/azurerm_policy_assignment"

  name_prefix       = var.environment
  allowed_locations = [for _, r in var.regions : r.location]
}

module "regional_3tier" {
  for_each = var.regions
  source   = "../regional_3tier"

  name_prefix                     = "${var.environment}-${each.key}"
  unique_suffix                   = "${var.unique_suffix}${substr(each.key, 0, 2)}"
  location                        = each.value.location
  address_space                   = each.value.address_space
  subnet_prefixes                 = each.value.subnet_prefixes
  vm_sizes                        = var.vm_sizes
  enable_vpn_gateway              = each.value.enable_vpn_gateway
  enable_storage_private_endpoint = each.value.enable_storage_private_endpoint
  waf_mode                        = var.waf_mode
  appgw_capacity                  = var.appgw_capacity
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  tags                            = module.regional_tags[each.key].tags
}

module "azurerm_cdn_frontdoor" {
  source = "../../modules/azurerm_cdn_frontdoor"

  name_prefix         = var.environment
  resource_group_name = module.global_edge_rg.name
  tags                = module.global_tags.tags

  regional_origins = {
    for k, r in var.regions : k => {
      host_name = module.regional_3tier[k].appgw_public_ip
      priority  = r.frontdoor_priority
      weight    = r.frontdoor_weight
    }
  }
}
