# ================================================================
# SentinelOps — Orquestador Outputs
# ================================================================

output "vector_vm_private_ip" {
  description = "IP privada principal de la NIC de Vector"
  value       = module.compute.vector_private_ip
}

output "loki_vm_private_ip" {
  description = "IP privada principal de la NIC de Loki"
  value       = module.compute.loki_private_ip
}

output "event_hub_namespace_name" {
  description = "Nombre del namespace de Event Hubs"
  value       = module.event_hub.ns_name
}

output "key_vault_uri" {
  description = "URI del Key Vault central"
  value       = module.key_vault.key_vault_uri
}

output "storage_account_name" {
  description = "Nombre del Storage Account para Cold Tier"
  value       = module.storage.st_name
}
