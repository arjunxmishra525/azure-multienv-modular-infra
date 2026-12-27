output "appgw_public_ip" {
  value = module.azurerm_application_gateway.appgw_public_ip
}

output "ilb_private_ip" {
  value = module.azurerm_lb.ilb_private_ip
}

output "firewall_private_ip" {
  value = module.azurerm_firewall.firewall_private_ip
}

output "key_vault_id" {
  value = module.azurerm_key_vault.key_vault_id
}

output "storage_private_endpoint_ip" {
  value = var.enable_storage_private_endpoint ? module.azurerm_storage_account[0].storage_private_endpoint_ip : null
}
