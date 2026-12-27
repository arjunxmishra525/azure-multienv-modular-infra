output "nsg_ids" {
  description = "Map of NSG resource IDs keyed by tier (frontend, backend, database)."
  value       = { for k, n in azurerm_network_security_group.this : k => n.id }
}
