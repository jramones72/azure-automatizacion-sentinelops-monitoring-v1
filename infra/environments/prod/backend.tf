# ================================================================
# SentinelOps — Backend Remoto para Terraform State
# Almacena el estado en Azure Storage con encriptación y RBAC
# ================================================================

terraform {
  backend "azurerm" {
    # Configuración dinámica basada en variables de entorno
    # Se puede sobreescribir con -backend-config en terraform init
    
    # Configuración mínima requerida (se completa con backend.hcl)
    key = "sentinelops/prod.terraform.tfstate"
    
    # Habilitar autenticación con Azure AD (recomendado)
    use_azuread_auth = true
    
    # Habilitar snapshots del estado para recuperación
    snapshot = true
  }
}

# Nota: Para usar este backend, crear primero el Storage Account:
# 1. Crear Resource Group: rg-terraform-state-{region}
# 2. Crear Storage Account: sttfstate{subscription_id_short}
# 3. Crear Container: terraform-state
# 4. Configurar backend.hcl con los valores específicos

# Ejemplo de backend.hcl:
# resource_group_name  = "rg-terraform-state-eastus"
# storage_account_name = "sttfstatea1b2c3d4"
# container_name       = "terraform-state"
# key                  = "sentinelops/prod.terraform.tfstate"