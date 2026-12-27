output "storage_account_id" {
  description = "Resource ID of the Storage Account."
  value       = azurerm_storage_account.this.id
}

output "storage_private_endpoint_ip" {
  description = "Private IP assigned to the Storage Account Private Endpoint."
  value       = azurerm_private_endpoint.blob.private_service_connection[0].private_ip_address
}
