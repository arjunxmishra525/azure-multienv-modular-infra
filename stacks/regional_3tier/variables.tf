variable "name_prefix" {
  description = "Naming prefix for the regional stack."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "name_prefix must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "unique_suffix" {
  description = "Short unique suffix for Key Vault and Storage names."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,8}$", var.unique_suffix))
    error_message = "unique_suffix must be 2 to 8 lowercase alphanumeric characters."
  }
}

variable "location" {
  description = "Azure region."
  type        = string

  validation {
    condition     = contains(["centralindia", "southindia", "eastus", "eastus2", "westus2"], var.location)
    error_message = "location must be an approved India or USA Azure region."
  }
}

variable "address_space" {
  description = "VNet CIDR address space."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Subnet CIDR layout."
  type = object({
    frontend         = string
    backend          = string
    database         = string
    bastion          = string
    appgw            = string
    firewall         = string
    gateway          = optional(string, "")
    private_endpoint = optional(string, "")
  })
}

variable "vm_sizes" {
  description = "VM SKU sizes per tier."
  type = object({
    frontend = string
    backend  = string
    database = string
  })
}

variable "enable_vpn_gateway" {
  type    = bool
  default = false
}

variable "enable_storage_private_endpoint" {
  type    = bool
  default = false
}

variable "waf_mode" {
  type    = string
  default = "Prevention"
}

variable "appgw_capacity" {
  type    = number
  default = 2
}

variable "admin_username" {
  type    = string
  default = "azureadmin"
}

variable "admin_password" {
  type      = string
  sensitive = true
  default   = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
