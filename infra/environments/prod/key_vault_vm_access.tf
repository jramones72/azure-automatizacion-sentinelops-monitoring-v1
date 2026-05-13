# Políticas de Key Vault para las VMs (tras crear compute) — evita ciclo KV ↔ compute.

resource "azurerm_key_vault_access_policy" "vector_vm" {
  key_vault_id = module.key_vault.key_vault_id
  tenant_id    = var.tenant_id
  object_id    = module.compute.vector_principal_id

  secret_permissions = ["Get", "List"]
  key_permissions    = ["Get", "UnwrapKey", "WrapKey"]

  depends_on = [module.key_vault, module.compute]
}

resource "azurerm_key_vault_access_policy" "loki_vm" {
  key_vault_id = module.key_vault.key_vault_id
  tenant_id    = var.tenant_id
  object_id    = module.compute.loki_principal_id

  secret_permissions = ["Get", "List"]
  key_permissions    = ["Get", "UnwrapKey", "WrapKey"]

  depends_on = [module.key_vault, module.compute]
}
