output "key_vault_id" {
  description = "Resource ID of the regional Azure Key Vault."
  value       = azurerm_key_vault.this.id
}

output "key_vault_uri" {
  description = "Vault URI of Azure Key Vault."
  value       = azurerm_key_vault.this.vault_uri
}
