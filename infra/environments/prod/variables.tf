# --- INFRAESTRUCTURA EXISTENTE (INTERACTIVO) ---
variable "existing_resource_group_name" {
  description = "RG donde reside tu red y VMs"
  type        = string
}

variable "existing_vnet_name" {
  description = "Nombre de tu Virtual Network actual"
  type        = string
}

variable "existing_subnet_data_name" {
  description = "Subnet para Private Endpoints"
  type        = string
}

# --- CONFIGURACIÓN GLOBAL ---
variable "location" {
  description = "Región de Azure"
  type        = string
  default     = "eastus"
}

variable "admin_email" {
  description = "Email para alertas Sev0/Sev1"
  type        = string
}

variable "tags" {
  description = "ES: Etiquetas de Gobernanza | EN: Governance Tags"
  type        = map(string)
  default = {
    Cliente       = "Mercately",
    Environment   = "prd",
    CostCenter    = "IT-Infrastructure-001",
    Department    = "Engineering-Cloud",
    Project       = "SentinelOps-Observability",
    ManagedBy     = "Terraform",
    DeploymentDay = "2026-05-12",
    BillingModel  = "PayAsYouGo", # Opciones: PayAsYouGo, Reserved, Spot
    Criticality   = "High"
  }
}

# --- SEGURIDAD: KEY VAULT & ENCRYPTION ---
variable "tenant_id" {
  description = "Azure AD Tenant ID"
  type        = string
}

variable "telegram_bot_token" {
  description = "Token del Bot de Telegram para alertas Sev0"
  type        = string
  sensitive   = true
}

variable "slack_webhook_url" {
  description = "Slack Webhook URL para alertas Sev1"
  type        = string
  sensitive   = true
}

# --- SUBSCRIPTION ID (para notificaciones y cost optimization) ---
variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

# --- GOOGLE WORKSPACE (para notificaciones) ---
variable "gmail_smtp_user" {
  description = "Email de Google Workspace para notificaciones"
  type        = string
  sensitive   = true
}

variable "gmail_smtp_app_password" {
  description = "App Password de Google Workspace (16 chars)"
  type        = string
  sensitive   = true
}

# --- SSH KEY (para acceso a VMs) ---
variable "ssh_public_key" {
  description = "SSH Public Key para acceso a las VMs"
  type        = string
  sensitive   = true
}
