output "st_name" {
  description = "ES: Nombre de la Storage Account | EN: Storage Account name"
  value       = azurerm_storage_account.st.name
}

output "st_id" {
  description = "ES: ID de la Storage Account | EN: Storage Account ID"
  value       = azurerm_storage_account.st.id
}
