resource "azurerm_consumption_budget_resource_group" "budget" {
  name              = "budget-obs-prd-001"
  resource_group_id = var.rg_id
  amount            = 200
  time_grain        = "Monthly"

  time_period {
    start_date = "2026-05-01T00:00:00Z"
  }

  # Alerta al 80% ($144 USD) — Sev3: Monitoreo proactivo
  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    contact_groups = [var.action_group_id]
  }

  # Alerta al 95% ($171 USD) — Sev1: Acción inmediata requerida
  notification {
    enabled        = true
    threshold      = 95
    operator       = "GreaterThan"
    contact_groups = [var.action_group_id]
  }
}
