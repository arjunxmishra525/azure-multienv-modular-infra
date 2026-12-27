output "frontdoor_endpoint_hostname" {
  description = "Global Azure Front Door hostname serving India and USA regions."
  value       = module.azurerm_cdn_frontdoor.frontdoor_endpoint_hostname
}

output "regional_endpoints" {
  description = "Summary of regional Application Gateway, ILB, Firewall, Key Vault, and Storage PE outputs."
  value       = module.regional_3tier
}
