output "bastion_id" {
  description = "Resource ID of Azure Bastion."
  value       = azurerm_bastion_host.this.id
}

output "bastion_dns_name" {
  description = "DNS name of Azure Bastion."
  value       = azurerm_bastion_host.this.dns_name
}
