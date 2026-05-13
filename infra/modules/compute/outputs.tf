output "vector_vm_id" {
  description = "ID de la VM Vector Aggregator"
  value       = azurerm_linux_virtual_machine.vector.id
}

output "vector_vm_name" {
  description = "Nombre de la VM Vector Aggregator"
  value       = azurerm_linux_virtual_machine.vector.name
}

output "vector_principal_id" {
  description = "Managed Identity Principal ID de la VM Vector (para Key Vault access)"
  value       = azurerm_linux_virtual_machine.vector.identity[0].principal_id
}

output "vector_os_disk_id" {
  description = "ARM resource ID del OS disk de Vector (para snapshots)"
  value       = data.azurerm_managed_disk.vector_os.id
}

output "loki_vm_id" {
  description = "ID de la VM Loki Ingestor"
  value       = azurerm_linux_virtual_machine.loki.id
}

output "loki_vm_name" {
  description = "Nombre de la VM Loki Ingestor"
  value       = azurerm_linux_virtual_machine.loki.name
}

output "loki_principal_id" {
  description = "Managed Identity Principal ID de la VM Loki (para Key Vault access)"
  value       = azurerm_linux_virtual_machine.loki.identity[0].principal_id
}

output "loki_os_disk_id" {
  description = "ARM resource ID del OS disk de Loki (para snapshots)"
  value       = data.azurerm_managed_disk.loki_os.id
}

output "vector_private_ip" {
  description = "IP privada de la NIC Vector"
  value       = azurerm_network_interface.vector.private_ip_address
}

output "loki_private_ip" {
  description = "IP privada de la NIC Loki"
  value       = azurerm_network_interface.loki.private_ip_address
}
