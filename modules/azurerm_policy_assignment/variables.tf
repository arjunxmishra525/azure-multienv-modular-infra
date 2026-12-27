variable "name_prefix" {
  description = "Naming prefix for Azure Policy assignments."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "name_prefix must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "allowed_locations" {
  description = "List of approved Azure regions (Central India & East US)."
  type        = list(string)
  default     = ["centralindia", "eastus"]

  validation {
    condition     = length(var.allowed_locations) > 0 && alltrue([for loc in var.allowed_locations : contains(["centralindia", "southindia", "eastus", "eastus2", "westus2"], loc)])
    error_message = "allowed_locations must contain approved India/USA Azure regions."
  }
}
