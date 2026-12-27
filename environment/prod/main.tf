terraform {
  required_version = ">= 1.6.0"
  backend "azurerm" {}
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = false
    }
  }
}

module "platform" {
  source = "../../stacks/multiregion_platform"

  environment     = "prod"
  unique_suffix   = var.unique_suffix
  waf_mode        = var.waf_mode
  appgw_capacity  = var.appgw_capacity
  vm_sizes        = var.vm_sizes
  regions         = var.regions
  admin_username  = var.admin_username
  admin_password  = var.admin_password
  governance_tags = var.governance_tags
  extra_tags      = var.extra_tags
}
