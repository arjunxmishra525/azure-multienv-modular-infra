output "allowed_locations_policy_assignment_id" {
  description = "ID of the Azure Policy assignment restricting deployments to India & USA."
  value       = azurerm_subscription_policy_assignment.allowed_locations.id
}
