variable "rg_name" {
  description = "Resource Group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "tenant_id" {
  description = "Azure AD Tenant ID"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for network ACLs (private access only)"
  type        = string
}

variable "telegram_bot_token" {
  description = "Telegram Bot Token para alertas Sev0"
  type        = string
  sensitive   = true
}

variable "slack_webhook_url" {
  description = "Slack Webhook URL para alertas Sev1"
  type        = string
  sensitive   = true
}

variable "eventhub_connection_string" {
  description = "Event Hub primary connection string"
  type        = string
  sensitive   = true
}

variable "gmail_smtp_app_password" {
  description = "Google Workspace App Password (16 chars) — generado en myaccount.google.com/apppasswords"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Governance tags"
  type        = map(string)
  default     = {}
}

