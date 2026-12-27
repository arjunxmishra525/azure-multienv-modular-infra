variable "name" {
  description = "Name of the Azure Resource Group."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9._()-]+$", var.name)) && length(var.name) >= 3
    error_message = "Resource Group name must be at least 3 valid Azure characters."
  }
}

variable "location" {
  description = "Azure region for the Resource Group."
  type        = string

  validation {
    condition     = contains(["centralindia", "southindia", "eastus", "eastus2", "westus2"], var.location)
    error_message = "location must be an approved India or USA Azure region."
  }
}

variable "tags" {
  description = "Mandatory governance tags."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["Environment", "Owner", "CostCenter", "ManagedBy"] : contains(keys(var.tags), k) && length(trimspace(var.tags[k])) > 0])
    error_message = "tags must include non-empty mandatory keys: Environment, Owner, CostCenter, ManagedBy."
  }
}
