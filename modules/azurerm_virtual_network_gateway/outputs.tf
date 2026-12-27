output "vpn_gateway_id" {
  description = "Resource ID of the Virtual Network Gateway."
  value       = azurerm_virtual_network_gateway.this.id
}
