output "vector_snapshot_id" {
  value       = azurerm_snapshot.vector_os_disk.id
  description = "ID of the Vector VM OS disk snapshot"
}

output "loki_snapshot_id" {
  value       = azurerm_snapshot.loki_os_disk.id
  description = "ID of the Loki VM OS disk snapshot"
}
