output "budget_id" {
  description = "ES: ID del presupuesto FinOps | EN: FinOps consumption budget ID"
  value       = azurerm_consumption_budget_resource_group.budget.id
}
