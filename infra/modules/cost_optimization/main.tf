# =====================================================
# SentinelOps — Módulo de Optimización de Costos (FinOps)
# Implementa estrategias avanzadas de ahorro en Azure
# =====================================================

# --- Export de Cost Management a Storage ---
resource "azurerm_cost_management_export_resource_group" "sentinelops" {
  name                    = "sentinelops-cost-export"
  resource_group_id       = var.rg_id
  recurrence_type         = "Monthly"
  recurrence_period_start = "2026-05-01T00:00:00Z"
  recurrence_period_end   = "2099-12-31T00:00:00Z"  # Prácticamente infinito

  export_data_storage_location {
    container_id     = azurerm_storage_container.cost_reports.id
    root_folder_path = "cost-exports"
  }

  export_data_options {
    type       = "Usage"
    time_frame = "MonthToDate"
  }
}

# --- Storage Container para reportes de costos ---
resource "azurerm_storage_container" "cost_reports" {
  name                  = "cost-reports"
  storage_account_name  = var.storage_account_name
  container_access_type = "private"
}

# --- Budget Alert mejorado (con forecast) ---
resource "azurerm_consumption_budget_resource_group" "sentinelops_enhanced" {
  name              = "sentinelops-budget-enhanced"
  resource_group_id = var.rg_id

  amount     = var.monthly_budget
  time_grain = "Monthly"

  time_period {
    start_date = "2026-05-01T00:00:00Z"
    end_date   = "2099-12-31T00:00:00Z"
  }

  # Alertas más granulares
  notification {
    enabled        = true
    threshold      = 50.0
    operator       = "GreaterThan"
    threshold_type = "Actual"
    
    contact_emails = var.alert_emails
    contact_groups = [var.action_group_id]
    
    # Notificar también en forecast
    contact_roles = ["Owner", "Contributor"]
  }

  notification {
    enabled        = true
    threshold      = 80.0
    operator       = "GreaterThan"
    threshold_type = "Actual"
    
    contact_emails = var.alert_emails
    contact_groups = [var.action_group_id]
  }

  notification {
    enabled        = true
    threshold      = 95.0
    operator       = "GreaterThan"
    threshold_type = "Actual"
    
    contact_emails = var.alert_emails
    contact_groups = [var.action_group_id]
  }

  # Alertas de forecast (proyección)
  notification {
    enabled        = true
    threshold      = 100.0
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    
    contact_emails = var.alert_emails
    contact_groups = [var.action_group_id]
  }
}

# Azure Policy de "Advisor cost" requiere un policySetDefinitionId real por tenant/suscripción.
# Asignación omitida hasta definir una initiative válida en Azure Policy.

# --- Auto-shutdown para VMs de desarrollo (si aplica) ---
# Nota: Para entornos de producción, considerar reservas en lugar de auto-shutdown
resource "azurerm_dev_test_global_vm_shutdown_schedule" "vector_dev" {
  count = var.environment == "dev" ? 1 : 0

  virtual_machine_id = var.vector_vm_id
  location           = var.location
  enabled            = true

  daily_recurrence_time = "1900"
  timezone             = "UTC"

  notification_settings {
    enabled         = true
    time_in_minutes = "30"
    webhook_url     = var.slack_webhook_url
  }
}

resource "azurerm_dev_test_global_vm_shutdown_schedule" "loki_dev" {
  count = var.environment == "dev" ? 1 : 0

  virtual_machine_id = var.loki_vm_id
  location           = var.location
  enabled            = true

  daily_recurrence_time = "1900"
  timezone             = "UTC"

  notification_settings {
    enabled         = true
    time_in_minutes = "30"
    webhook_url     = var.slack_webhook_url
  }
}
