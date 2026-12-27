variable "environment" {
  description = "Deployment environment name (dev, qa, prod)."
  type        = string

  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "environment must be one of: dev, qa, prod."
  }
}

variable "unique_suffix" {
  description = "Short alphanumeric suffix for globally unique resources."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,6}$", var.unique_suffix))
    error_message = "unique_suffix must be 2 to 6 lowercase alphanumeric characters."
  }
}

variable "waf_mode" {
  description = "WAF mode (Detection for non-prod, Prevention for prod)."
  type        = string

  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_mode)
    error_message = "waf_mode must be either 'Detection' or 'Prevention'."
  }
}

variable "appgw_capacity" {
  description = "Application Gateway WAF_v2 instance count."
  type        = number

  validation {
    condition     = var.appgw_capacity >= 1 && var.appgw_capacity <= 10
    error_message = "appgw_capacity must be between 1 and 10."
  }
}

variable "vm_sizes" {
  description = "VM SKU sizes per tier."
  type = object({
    frontend = string
    backend  = string
    database = string
  })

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
  description = "Regional Landing Zone configuration map (india and usa)."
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

  validation {
    condition     = contains(keys(var.regions), "india") && contains(keys(var.regions), "usa")
    error_message = "regions must define both 'india' and 'usa' active-active stacks per the HLD."
  }
}

variable "admin_username" {
  type    = string
  default = "azureadmin"

  validation {
    condition     = !contains(["admin", "administrator", "root", "test"], lower(var.admin_username)) && length(var.admin_username) >= 4
    error_message = "admin_username must be at least 4 characters and not a reserved OS username."
  }
}

variable "admin_password" {
  type      = string
  sensitive = true
  default   = null

  validation {
    condition     = var.admin_password == null || length(var.admin_password) >= 12
    error_message = "When provided, admin_password must be at least 12 characters long."
  }
}

variable "governance_tags" {
  description = "Reusable enterprise governance tag parameters consumed by modules/azurerm_tags."
  type = object({
    owner               = string
    cost_center         = string
    project             = optional(string, "Azure-MultiRegion-3Tier")
    managed_by          = optional(string, "Terraform")
    data_classification = optional(string, "Confidential")
  })
}

variable "extra_tags" {
  description = "Optional extra tags merged across all resources."
  type        = map(string)
  default     = {}
}
