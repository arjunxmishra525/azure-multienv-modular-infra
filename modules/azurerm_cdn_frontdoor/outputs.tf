output "frontdoor_endpoint_hostname" {
  description = "Global Azure Front Door hostname accessed by end users."
  value       = azurerm_cdn_frontdoor_endpoint.this.host_name
}
