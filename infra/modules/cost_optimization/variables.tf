# =====================================================
# SentinelOps — Variables del módulo de Optimización de Costos
# =====================================================

variable "rg_id" {
  description = "ID del Resource Group para monitoreo de costos"
  type        = string
}

variable "storage_account_name" {
  description = "Nombre del Storage Account para exportar reportes de costos"
  type        = string
}

variable "monthly_budget" {
  description = "Presupuesto mensual en USD"
  type        = number
  default     = 200.0
}

variable "alert_emails" {
  description = "Lista de emails para notificaciones de presupuesto"
  type        = list(string)
  default     = []
}

variable "action_group_id" {
  description = "ID del Action Group para notificaciones"
  type        = string
}

variable "subscription_id" {
  description = "ID de la suscripción Azure"
  type        = string
}

variable "location" {
  description = "Región de Azure"
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Entorno (dev, staging, prod)"
  type        = string
  default     = "prod"
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El entorno debe ser 'dev', 'staging' o 'prod'."
  }
}

variable "vector_vm_id" {
  description = "ID de la VM Vector (para auto-shutdown en dev)"
  type        = string
  default     = null
}

variable "loki_vm_id" {
  description = "ID de la VM Loki (para auto-shutdown en dev)"
  type        = string
  default     = null
}

variable "slack_webhook_url" {
  description = "URL de webhook de Slack para notificaciones"
  type        = string
  default     = ""
}

# Tags para tracking de costos
variable "tags" {
  description = "Tags para todos los recursos"
  type        = map(string)
  default = {
    project     = "sentinelops"
    environment = "prod"
    managedBy   = "terraform"
    costCenter  = "platform-engineering"
  }
}