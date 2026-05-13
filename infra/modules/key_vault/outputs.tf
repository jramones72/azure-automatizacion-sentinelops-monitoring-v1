output "key_vault_id" {
  value       = azurerm_key_vault.kv.id
  description = "Key Vault resource ID"
}

output "key_vault_uri" {
  value       = azurerm_key_vault.kv.vault_uri
  description = "Key Vault URI for secret references"
}

output "disk_encryption_set_id" {
  value       = azurerm_disk_encryption_set.des.id
  description = "Disk Encryption Set ID — use this when creating VM OS disks"
}

output "disk_encryption_key_id" {
  value       = azurerm_key_vault_key.disk_encryption_key.id
  description = "Customer-Managed Key ID for disk encryption"
}
