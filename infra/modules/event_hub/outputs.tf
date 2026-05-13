output "hub_name" {
  description = "ES: Nombre del Event Hub | EN: Event Hub name"
  value       = azurerm_eventhub.hub.name
}

output "ns_name" {
  description = "ES: Nombre del Namespace | EN: Event Hub Namespace name"
  value       = azurerm_eventhub_namespace.ns.name
}

output "ns_connection_string" {
  description = "ES: Connection string del Namespace | EN: Namespace primary connection string"
  value       = azurerm_eventhub_namespace.ns.default_primary_connection_string
  sensitive   = true
}

output "id" {
  description = "ES: ID del Namespace de Event Hub | EN: Event Hub Namespace resource ID"
  value       = azurerm_eventhub_namespace.ns.id
}
