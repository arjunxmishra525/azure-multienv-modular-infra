output "ilb_id" {
  description = "Resource ID of the Internal Load Balancer."
  value       = azurerm_lb.this.id
}

output "ilb_private_ip" {
  description = "Private IP address of the Internal Load Balancer."
  value       = azurerm_lb.this.frontend_ip_configuration[0].private_ip_address
}

output "backend_address_pool_id" {
  description = "Backend address pool ID for Backend VM NIC associations."
  value       = azurerm_lb_backend_address_pool.this.id
}
