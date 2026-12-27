variable "name_prefix" {
  description = "Naming prefix for the regional VNet (e.g., prod-india)."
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

variable "address_space" {
  description = "CIDR address space assigned to the Virtual Network."
  type        = list(string)

  validation {
    condition     = length(var.address_space) > 0 && alltrue([for cidr in var.address_space : can(cidrhost(cidr, 0))])
    error_message = "address_space must contain valid IPv4 CIDR blocks."
  }
}

variable "subnet_prefixes" {
  description = "CIDR prefixes for each subnet in the 3-tier HLD."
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

  validation {
    condition = (
      can(cidrhost(var.subnet_prefixes.frontend, 0)) &&
      can(cidrhost(var.subnet_prefixes.backend, 0)) &&
      can(cidrhost(var.subnet_prefixes.database, 0)) &&
      can(cidrhost(var.subnet_prefixes.bastion, 0)) &&
      can(cidrhost(var.subnet_prefixes.appgw, 0)) &&
      can(cidrhost(var.subnet_prefixes.firewall, 0)) &&
      (var.subnet_prefixes.gateway == "" || can(cidrhost(var.subnet_prefixes.gateway, 0))) &&
      (var.subnet_prefixes.private_endpoint == "" || can(cidrhost(var.subnet_prefixes.private_endpoint, 0)))
    )
    error_message = "All configured subnet_prefixes must be valid IPv4 CIDR blocks."
  }
}

variable "enable_vpn_gateway" {
  description = "Provision GatewaySubnet for Azure VPN Gateway."
  type        = bool
  default     = false
}

variable "enable_private_endpoints" {
  description = "Provision PrivateEndpointSubnet for Storage Private Endpoints."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Governance tags."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["Environment", "Owner", "CostCenter", "ManagedBy"] : contains(keys(var.tags), k) && length(trimspace(var.tags[k])) > 0])
    error_message = "tags must include non-empty mandatory keys: Environment, Owner, CostCenter, ManagedBy."
  }
}
