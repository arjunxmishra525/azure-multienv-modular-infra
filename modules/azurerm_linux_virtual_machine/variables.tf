variable "name_prefix" {
  description = "Naming prefix for regional VMs."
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
  description = "Map of subnet IDs for frontend, backend, and database tiers."
  type        = map(string)

  validation {
    condition     = alltrue([for tier in ["frontend", "backend", "database"] : contains(keys(var.workload_subnet_ids), tier)])
    error_message = "workload_subnet_ids must include keys: frontend, backend, database."
  }
}

variable "internal_lb_backend_pool_id" {
  description = "Internal Load Balancer backend pool ID for Backend VMs."
  type        = string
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
  description = "Optional admin password (injected via TF_VAR_admin_password); falls back to random_password when null."
  type        = string
  sensitive   = true
  default     = null

  validation {
    condition     = var.admin_password == null || length(var.admin_password) >= 12
    error_message = "When provided, admin_password must be at least 12 characters long."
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
