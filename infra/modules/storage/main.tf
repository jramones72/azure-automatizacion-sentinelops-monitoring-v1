resource "azurerm_storage_account" "st" {
  name                = "stobsprdeus001"
  resource_group_name = var.rg_name
  location            = var.location
  account_tier        = "Standard"
  account_replication_type = "LRS"

  # Acceso público al endpoint habilitado pero bloqueado por reglas (solo VNet + servicios Azure).
  # Necesario para exportes de Cost Management y Private Link opcional sin bloquear por completo el dataplane.
  public_network_access_enabled = true
  shared_access_key_enabled      = false # Forzar Managed Identity

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [var.subnet_id]
  }

  tags = var.tags
}

resource "azurerm_storage_management_policy" "policy" {
  storage_account_id = azurerm_storage_account.st.id
  rule {
    name    = "LogsLifecycle"
    enabled = true
    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 30
        delete_after_days_since_modification_greater_than       = 180
      }
    }
  }
}
