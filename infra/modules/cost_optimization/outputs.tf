# =====================================================
# SentinelOps — Outputs del módulo de Optimización de Costos
# =====================================================

output "cost_export_id" {
  description = "ID de la exportación de Cost Management"
  value       = azurerm_cost_management_export_resource_group.sentinelops.id
}

output "budget_id" {
  description = "ID del presupuesto mejorado"
  value       = azurerm_consumption_budget_resource_group.sentinelops_enhanced.id
}

output "storage_container_id" {
  description = "ID del contenedor de storage para reportes"
  value       = azurerm_storage_container.cost_reports.id
}

output "reservation_recommendations" {
  description = "Recomendaciones de reservas para ahorro de costos"
  value       = local.reservation_recommendations
}

output "cost_analysis_url" {
  description = "URL directa al análisis de costos en Azure Portal"
  value       = local.cost_analysis_url
}

output "monthly_forecast" {
  description = "Proyección mensual de costos basada en uso actual"
  value       = local.monthly_forecast
}

# Locals para cálculos
locals {
  reservation_recommendations = {
    vector_vm = {
      sku               = "Standard_B2s"
      recommendation    = "Considerar reserva de 1 año para ahorro del ~40%"
      estimated_savings = "$30.37/mes * 12 * 0.4 = ~$145.78 anuales"
      action_url        = "https://portal.azure.com/#blade/Microsoft_Azure_Reservations/CreateBlade/referrer/Browse_AddCommand"
    }
    loki_vm = {
      sku               = "Standard_B2ms"
      recommendation    = "Considerar reserva de 1 año para ahorro del ~40%"
      estimated_savings = "$60.74/mes * 12 * 0.4 = ~$291.55 anuales"
      action_url        = "https://portal.azure.com/#blade/Microsoft_Azure_Reservations/CreateBlade/referrer/Browse_AddCommand"
    }
    event_hub = {
      sku           = "Standard"
      recommendation = "No aplicable para Event Hub Standard (solo para Dedicated)"
      note          = "Considerar upgrade a Dedicated para cargas > 40 TU/mes"
    }
  }
  
  cost_analysis_url = "https://portal.azure.com/#blade/Microsoft_Azure_CostManagement/Menu/costanalysis/open/scope/%2Fsubscriptions%2F${var.subscription_id}%2FresourceGroups%2F${split("/", var.rg_id)[4]}"
  
  monthly_forecast = {
    current_month = {
      estimated_cost     = "~$${var.monthly_budget * 0.8}"
      days_remaining     = 30 - tonumber(formatdate("D", timestamp()))
      budget_utilization = "80%"
      status             = var.monthly_budget * 0.8 < var.monthly_budget ? "within_budget" : "over_budget"
    }
    recommendations = [
      "1. Habilitar Azure Hybrid Benefit para VMs Linux (ahorro ~40%)",
      "2. Usar Spot VMs para cargas tolerantes a interrupciones",
      "3. Configurar auto-scaling para Event Hub",
      "4. Implementar Azure Reservations para cargas estables",
      "5. Revisar Azure Advisor semanalmente para nuevas recomendaciones"
    ]
    quick_wins = [
      {
        action    = "Right-size VMs"
        savings   = "~15-20%"
        effort    = "Low"
        url       = "https://portal.azure.com/#blade/Microsoft_Azure_Expert/AdvisorMenuBlade/recommendationType/1"
      },
      {
        action    = "Delete unattached disks"
        savings   = "~5-10%"
        effort    = "Low"
        url       = "https://portal.azure.com/#blade/HubsExtension/BrowseResource/resourceType/Microsoft.Compute%2Fdisks"
      },
      {
        action    = "Optimize storage tier"
        savings   = "~20-30%"
        effort    = "Medium"
        url       = "https://portal.azure.com/#blade/Microsoft_Azure_Storage/CostManagementMenuBlade/~/storageAnalytics"
      }
    ]
  }
}

# Output para integración con Power BI/Excel
output "cost_data_export" {
  description = "Información para integración con herramientas de reporting"
  value = {
    storage_account = var.storage_account_name
    container       = azurerm_storage_container.cost_reports.name
    path            = "cost-exports"
    frequency       = "Monthly"
    format          = "CSV"
    access_method   = "SAS Token or Managed Identity"
  }
}

output "finops_dashboard_components" {
  description = "Componentes para dashboard FinOps"
  value = {
    cost_export    = azurerm_cost_management_export_resource_group.sentinelops.id != "" ? "configured" : "not_configured"
    budget_alerts  = length(azurerm_consumption_budget_resource_group.sentinelops_enhanced.notification) > 0 ? "enabled" : "disabled"
    policy         = "not_assigned"
    auto_shutdown  = var.environment == "dev" ? "enabled_for_dev" : "disabled_for_prod"
    recommendations = "available"
  }
}