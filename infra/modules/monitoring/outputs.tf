output "cpu_alert_id" {
  description = "ES: ID de la alerta de CPU | EN: CPU metric alert ID"
  value       = azurerm_monitor_metric_alert.vm_cpu.id
}

output "heartbeat_alert_id" {
  description = "ES: ID de la alerta de Heartbeat | EN: Heartbeat metric alert ID"
  value       = azurerm_monitor_metric_alert.vm_heartbeat.id
}
