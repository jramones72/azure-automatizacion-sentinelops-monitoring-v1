output "action_group_id" {
  description = "ID del Action Group para referenciar en alertas"
  value       = azurerm_monitor_action_group.main.id
}

output "logic_app_name" {
  description = "ES: Nombre de la Logic App | EN: Logic App workflow name"
  value       = azurerm_logic_app_workflow.logic.name
}

output "logic_app_id" {
  description = "ID de la Logic App para alertas de monitoring"
  value       = azurerm_logic_app_workflow.logic.id
}

