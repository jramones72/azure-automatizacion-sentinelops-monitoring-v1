output "vault_name" {
  description = "ES: Nombre del Recovery Services Vault | EN: Recovery Services Vault name"
  value       = azurerm_recovery_services_vault.vault.name
}

output "vault_id" {
  description = "ES: ID del Recovery Services Vault | EN: Recovery Services Vault ID"
  value       = azurerm_recovery_services_vault.vault.id
}

output "policy_id" {
  description = "ES: ID de la política de backup diario | EN: Daily backup policy ID"
  value       = azurerm_backup_policy_vm.daily.id
}

output "vector_vm_backup_id" {
  description = "ES: ID del item de backup de la VM Vector | EN: Vector VM backup item ID"
  value       = azurerm_backup_protected_vm.vector_vm.id
}

output "loki_vm_backup_id" {
  description = "ES: ID del item de backup de la VM Loki | EN: Loki VM backup item ID"
  value       = azurerm_backup_protected_vm.loki_vm.id
}
