output "appgw_id" {
  description = "Resource ID of Application Gateway."
  value       = azurerm_application_gateway.this.id
}

output "appgw_public_ip" {
  description = "Public IP registered as an origin in Azure Front Door."
  value       = azurerm_public_ip.this.ip_address
}

output "waf_policy_id" {
  description = "Resource ID of the WAF Policy."
  value       = azurerm_web_application_firewall_policy.this.id
}
