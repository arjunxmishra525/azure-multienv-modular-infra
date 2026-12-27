variable "name_prefix" {
  description = "Naming prefix for Azure Front Door."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "name_prefix must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "resource_group_name" {
  description = "Shared global edge Resource Group name."
  type        = string
}

variable "regional_origins" {
  description = "Map of regional Application Gateway endpoints (India & USA)."
  type = map(object({
    host_name = string
    priority  = number
    weight    = number
  }))

  validation {
    condition     = length(var.regional_origins) >= 1 && alltrue([for _, o in var.regional_origins : o.priority >= 1 && o.weight >= 1 && o.weight <= 1000])
    error_message = "regional_origins must include at least 1 origin with priority >= 1 and weight between 1 and 1000."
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
