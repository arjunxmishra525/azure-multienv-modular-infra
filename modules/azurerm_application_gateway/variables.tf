variable "name_prefix" {
  description = "Naming prefix for Application Gateway and WAF Policy."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "name_prefix must contain only lowercase letters, numbers, and hyphens."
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

variable "resource_group_name" {
  description = "Target Resource Group name."
  type        = string
}

variable "appgw_subnet_id" {
  description = "Subnet ID dedicated to Application Gateway."
  type        = string
}

variable "frontend_vm_private_ips" {
  description = "Private IPs of Frontend VMs in FrontendSubnet."
  type        = list(string)

  validation {
    condition     = length(var.frontend_vm_private_ips) >= 1
    error_message = "frontend_vm_private_ips must contain at least one Frontend VM IP."
  }
}

variable "waf_mode" {
  description = "WAF enforcement mode: Prevention or Detection."
  type        = string
  default     = "Prevention"

  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_mode)
    error_message = "waf_mode must be either 'Detection' or 'Prevention'."
  }
}

variable "capacity" {
  description = "WAF_v2 instance capacity."
  type        = number
  default     = 2

  validation {
    condition     = var.capacity >= 1 && var.capacity <= 10
    error_message = "Application Gateway capacity must be between 1 and 10."
  }
}

variable "tags" {
  description = "Governance tags."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["Environment", "Owner", "CostCenter", "ManagedBy"] : contains(keys(var.tags), k) && length(trimspace(var.tags[k])) > 0])
    error_message = "tags must include non-empty mandatory keys: Environment, Owner, CostCenter, ManagedBy."
  }
}
