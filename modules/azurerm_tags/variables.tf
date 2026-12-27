variable "environment" {
  description = "Target deployment environment (dev, qa, prod)."
  type        = string

  validation {
    condition     = contains(["dev", "qa", "prod"], lower(var.environment))
    error_message = "environment must be one of: dev, qa, prod."
  }
}

variable "project" {
  description = "Workload or platform project identifier."
  type        = string
  default     = "Azure-MultiRegion-3Tier"

  validation {
    condition     = length(trimspace(var.project)) >= 3
    error_message = "project tag must be at least 3 characters long."
  }
}

variable "owner" {
  description = "Responsible engineering owner or team."
  type        = string

  validation {
    condition     = length(trimspace(var.owner)) >= 3
    error_message = "owner tag must be a non-empty string."
  }
}

variable "cost_center" {
  description = "FinOps cost center code."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9-]+$", var.cost_center))
    error_message = "cost_center tag must contain only alphanumeric characters and hyphens."
  }
}

variable "managed_by" {
  description = "Provisioning tool identifier."
  type        = string
  default     = "Terraform"

  validation {
    condition     = contains(["Terraform", "OpenTofu"], var.managed_by)
    error_message = "managed_by must be Terraform or OpenTofu."
  }
}

variable "data_classification" {
  description = "Data sensitivity level for governance compliance."
  type        = string
  default     = "Confidential"

  validation {
    condition     = contains(["Public", "Internal", "Confidential", "Restricted"], var.data_classification)
    error_message = "data_classification must be Public, Internal, Confidential, or Restricted."
  }
}

variable "region_role" {
  description = "Optional regional role label (india, usa, global)."
  type        = string
  default     = ""
}

variable "extra_tags" {
  description = "Optional additional custom tags merged on top of standard governance tags."
  type        = map(string)
  default     = {}
}
