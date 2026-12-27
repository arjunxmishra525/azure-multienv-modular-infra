variable "name_prefix" {
  description = "Naming prefix for regional Network Security Groups."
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

variable "workload_subnet_ids" {
  description = "Map of frontend, backend, and database subnet IDs."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["frontend", "backend", "database"] : contains(keys(var.workload_subnet_ids), k)])
    error_message = "workload_subnet_ids must contain keys: frontend, backend, database."
  }
}

variable "subnet_prefixes" {
  description = "Subnet CIDR layout for NSG rule evaluation."
  type = object({
    frontend = string
    backend  = string
    database = string
    bastion  = string
    appgw    = string
  })
}

variable "tags" {
  description = "Governance tags."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["Environment", "Owner", "CostCenter", "ManagedBy"] : contains(keys(var.tags), k) && length(trimspace(var.tags[k])) > 0])
    error_message = "tags must include non-empty mandatory keys: Environment, Owner, CostCenter, ManagedBy."
  }
}
