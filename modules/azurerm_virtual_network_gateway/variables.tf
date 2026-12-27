variable "name_prefix" {
  description = "Naming prefix for Azure VPN Gateway."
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

variable "gateway_subnet_id" {
  description = "Resource ID of GatewaySubnet."
  type        = string
}

variable "sku" {
  description = "VPN Gateway SKU."
  type        = string
  default     = "VpnGw1AZ"

  validation {
    condition     = contains(["VpnGw1", "VpnGw2", "VpnGw1AZ", "VpnGw2AZ"], var.sku)
    error_message = "sku must be an approved RouteBased VPN Gateway SKU."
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
