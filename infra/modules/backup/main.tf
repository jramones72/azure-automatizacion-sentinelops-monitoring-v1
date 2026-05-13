# =====================================================
# SentinelOps — Módulo de Backup y Resiliencia
# Backup Diario 23:00 UTC | Retención 30 días
# Restauración completa de VM disponible en < 1 hora
# =====================================================

# --- Recovery Services Vault (contenedor de backups) ---
resource "azurerm_recovery_services_vault" "vault" {
  name                = "rsv-sentinel-prd-001"
  location            = var.location
  resource_group_name = var.rg_name
  sku                 = "Standard"
  soft_delete_enabled = true  # Protección contra eliminación accidental (14 días)

  tags = var.tags
}

# --- Política de Backup Diario ---
resource "azurerm_backup_policy_vm" "daily" {
  name                = "policy-daily-backup-sentinel"
  resource_group_name = var.rg_name
  recovery_vault_name = azurerm_recovery_services_vault.vault.name

  # Backup diario a las 11:00 PM UTC (fuera de hora pico)
  backup {
    frequency = "Daily"
    time      = "23:00"
  }

  # Retención de 30 días de puntos de restauración diarios
  retention_daily {
    count = 30
  }

  # Retención semanal: 4 semanas (domingo)
  retention_weekly {
    count    = 4
    weekdays = ["Sunday"]
  }

  # Retención mensual: 12 meses (primer domingo de cada mes)
  retention_monthly {
    count    = 12
    weekdays = ["Sunday"]
    weeks    = ["First"]
  }
}

# --- Inscripción de VM Vector Aggregator al Backup ---
resource "azurerm_backup_protected_vm" "vector_vm" {
  resource_group_name = var.rg_name
  recovery_vault_name = azurerm_recovery_services_vault.vault.name
  source_vm_id        = var.vector_vm_id
  backup_policy_id    = azurerm_backup_policy_vm.daily.id
}

# --- Inscripción de VM Loki al Backup ---
resource "azurerm_backup_protected_vm" "loki_vm" {
  resource_group_name = var.rg_name
  recovery_vault_name = azurerm_recovery_services_vault.vault.name
  source_vm_id        = var.loki_vm_id
  backup_policy_id    = azurerm_backup_policy_vm.daily.id
}
