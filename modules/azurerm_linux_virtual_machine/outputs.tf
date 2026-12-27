output "frontend_vm_private_ips" {
  description = "Private IPs of Frontend VMs registered behind Application Gateway WAF."
  value = [
    azurerm_network_interface.this["frontend-1"].private_ip_address,
    azurerm_network_interface.this["frontend-2"].private_ip_address
  ]
}

output "backend_vm_private_ips" {
  description = "Private IPs of Backend VMs behind the Internal Load Balancer."
  value = [
    azurerm_network_interface.this["backend-1"].private_ip_address,
    azurerm_network_interface.this["backend-2"].private_ip_address
  ]
}

output "database_vm_private_ip" {
  description = "Private IP of Database VM inside DatabaseSubnet."
  value       = azurerm_network_interface.this["database-1"].private_ip_address
}

output "vm_principal_ids" {
  description = "Managed identity principal IDs for Key Vault RBAC assignment."
  value       = { for k, vm in azurerm_linux_virtual_machine.this : k => vm.identity[0].principal_id }
}
