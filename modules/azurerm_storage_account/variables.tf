variable "name_prefix" {
  description = "Naming prefix for Storage Account and Private Endpoint."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "name_prefix must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "unique_suffix" {
  description = "Short alphanumeric suffix ensuring globally unique Storage Account name."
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

variable "resource_group_name" {
  description = "Target Resource Group name."
  type        = string
}

variable "vnet_id" {
  description = "Regional VNet ID for Private DNS Zone linkage."
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID hosting the Storage Account Private Endpoint."
  type        = string
}

variable "tags" {
  description = "Governance tags."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["Environment", "Owner", "CostCenter", "ManagedBy"] : contains(keys(var.tags), k) && length(trimspace(var.tags[k])) > 0])
    error_message = "tags must include non-empty mandatory keys: Environment, Owner, CostCenter, ManagedBy."
  }
}
