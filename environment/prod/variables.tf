variable "unique_suffix" {
  description = "Short alphanumeric suffix for globally unique Key Vault and Storage names."
  type        = string
  default     = "pr01"

  validation {
    condition     = can(regex("^[a-z0-9]{2,6}$", var.unique_suffix))
    error_message = "unique_suffix must be 2 to 6 lowercase alphanumeric characters."
  }
}

variable "waf_mode" {
  description = "Application Gateway WAF enforcement mode."
  type        = string
  default     = "Prevention"

  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_mode)
    error_message = "waf_mode must be 'Detection' or 'Prevention'."
  }
}

variable "appgw_capacity" {
  description = "Application Gateway WAF_v2 instance capacity."
  type        = number
  default     = 2

  validation {
    condition     = var.appgw_capacity >= 1 && var.appgw_capacity <= 10
    error_message = "appgw_capacity must be between 1 and 10."
  }
}

variable "vm_sizes" {
  description = "VM SKU sizes per workload tier."
  type = object({
    frontend = string
    backend  = string
    database = string
  })
  default = {
    frontend = "Standard_D4s_v5"
    backend  = "Standard_D4s_v5"
    database = "Standard_E4s_v5"
  }

  validation {
    condition = (
      startswith(var.vm_sizes.frontend, "Standard_") &&
      startswith(var.vm_sizes.backend, "Standard_") &&
      startswith(var.vm_sizes.database, "Standard_")
    )
    error_message = "All vm_sizes must start with 'Standard_'."
  }
}

variable "regions" {
  description = "Active-active regional configurations for India and USA."
  type = map(object({
    location                        = string
    address_space                   = list(string)
    enable_vpn_gateway              = bool
    enable_storage_private_endpoint = bool
    frontdoor_priority              = number
    frontdoor_weight                = number
    subnet_prefixes = object({
      frontend         = string
      backend          = string
      database         = string
      bastion          = string
      appgw            = string
      firewall         = string
      gateway          = optional(string, "")
      private_endpoint = optional(string, "")
    })
  }))
  default = {
    india = {
      location                        = "centralindia"
      address_space                   = ["10.30.0.0/16"]
      enable_vpn_gateway              = true
      enable_storage_private_endpoint = true
      frontdoor_priority              = 1
      frontdoor_weight                = 50
      subnet_prefixes = {
        frontend         = "10.30.1.0/24"
        backend          = "10.30.2.0/24"
        database         = "10.30.3.0/24"
        bastion          = "10.30.4.0/26"
        appgw            = "10.30.5.0/24"
        firewall         = "10.30.6.0/26"
        gateway          = "10.30.7.0/27"
        private_endpoint = "10.30.8.0/24"
      }
    }
    usa = {
      location                        = "eastus"
      address_space                   = ["10.31.0.0/16"]
      enable_vpn_gateway              = false
      enable_storage_private_endpoint = false
      frontdoor_priority              = 1
      frontdoor_weight                = 50
      subnet_prefixes = {
        frontend = "10.31.1.0/24"
        backend  = "10.31.2.0/24"
        database = "10.31.3.0/24"
        bastion  = "10.31.4.0/26"
        appgw    = "10.31.5.0/24"
        firewall = "10.31.6.0/26"
      }
    }
  }

  validation {
    condition     = contains(keys(var.regions), "india") && contains(keys(var.regions), "usa")
    error_message = "regions must define both 'india' and 'usa'."
  }
}

variable "admin_username" {
  description = "Local administrator username (accessed via Azure Bastion)."
  type        = string
  default     = "azureadmin"

  validation {
    condition     = !contains(["admin", "administrator", "root", "test"], lower(var.admin_username)) && length(var.admin_username) >= 4
    error_message = "admin_username must be at least 4 characters and not a reserved OS username."
  }
}

variable "admin_password" {
  description = "Optional admin password via TF_VAR_admin_password; uses random_password when null."
  type        = string
  sensitive   = true
  default     = null

  validation {
    condition     = var.admin_password == null || length(var.admin_password) >= 12
    error_message = "When provided, admin_password must be at least 12 characters long."
  }
}

variable "governance_tags" {
  description = "Mandatory enterprise governance tags applied via modules/azurerm_tags."
  type = object({
    owner               = string
    cost_center         = string
    project             = optional(string, "Azure-MultiRegion-3Tier")
    managed_by          = optional(string, "Terraform")
    data_classification = optional(string, "Confidential")
  })
  default = {
    owner               = "Arjun Mishra"
    cost_center         = "Platform-Prod"
    project             = "Azure-MultiRegion-3Tier"
    managed_by          = "Terraform"
    data_classification = "Confidential"
  }

  validation {
    condition     = length(trimspace(var.governance_tags.owner)) >= 3 && can(regex("^[A-Za-z0-9-]+$", var.governance_tags.cost_center))
    error_message = "governance_tags.owner must be non-empty and cost_center must use alphanumeric characters/hyphens."
  }
}

variable "extra_tags" {
  description = "Optional extra tags merged across all resources."
  type        = map(string)
  default = {
    ComplianceScope = "HLD-Active-Active"
  }
}
