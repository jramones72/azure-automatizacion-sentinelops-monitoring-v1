# =====================================================
# SentinelOps — Módulo de Key Vault (Secretos + Encryption)
# Centraliza: Tokens, Connection Strings y Disk Encryption
# =====================================================

resource "azurerm_key_vault" "kv" {
  name                        = "kv-sentinel-prd-001"
  location                    = var.location
  resource_group_name         = var.rg_name
  sku_name                    = "standard"
  tenant_id                   = var.tenant_id
  soft_delete_retention_days  = 90
  purge_protection_enabled    = true   # Inmutabilidad: no se puede borrar antes de 90 días

  # Solo acceso desde la subnet privada
  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    virtual_network_subnet_ids = [var.subnet_id]
  }

  tags = var.tags
}

# Políticas de acceso para VMs (Get/List secrets, uso de clave CMK) se aplican
# en el root tras crear compute — ver infra/environments/prod/key_vault_vm_access.tf

# --- Key de Encryption para Disk Encryption Set ---
resource "azurerm_key_vault_key" "disk_encryption_key" {
  name         = "key-disk-encryption-sentinel"
  key_vault_id = azurerm_key_vault.kv.id
  key_type     = "RSA"
  key_size     = 2048

  key_opts = ["decrypt", "encrypt", "sign", "unwrapKey", "verify", "wrapKey"]
}

# --- Disk Encryption Set (OS Encryption con CMK) ---
resource "azurerm_disk_encryption_set" "des" {
  name                = "des-sentinel-prd-001"
  resource_group_name = var.rg_name
  location            = var.location
  key_vault_key_id    = azurerm_key_vault_key.disk_encryption_key.id

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

# --- Política de acceso para el Disk Encryption Set ---
resource "azurerm_key_vault_access_policy" "des_policy" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = azurerm_disk_encryption_set.des.identity[0].tenant_id
  object_id    = azurerm_disk_encryption_set.des.identity[0].principal_id

  key_permissions = ["Get", "UnwrapKey", "WrapKey"]
}

# --- Secrets: Tokens de Notificaciones ---
resource "azurerm_key_vault_secret" "telegram_token" {
  name         = "telegram-bot-token"
  value        = var.telegram_bot_token
  key_vault_id = azurerm_key_vault.kv.id
}

resource "azurerm_key_vault_secret" "slack_webhook" {
  name         = "slack-webhook-url"
  value        = var.slack_webhook_url
  key_vault_id = azurerm_key_vault.kv.id
}

resource "azurerm_key_vault_secret" "eventhub_conn" {
  name         = "eventhub-connection-string"
  value        = var.eventhub_connection_string
  key_vault_id = azurerm_key_vault.kv.id
}

# --- Secret: Google Workspace App Password ---
resource "azurerm_key_vault_secret" "gmail_app_password" {
  name         = "gmail-smtp-app-password"
  value        = var.gmail_smtp_app_password
  key_vault_id = azurerm_key_vault.kv.id
}

