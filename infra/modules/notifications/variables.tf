variable "rg_name" {
  description = "Resource Group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "admin_email" {
  description = "Email Google Workspace para alertas (ej: it-alerts@mercately.com)"
  type        = string
}

variable "tags" {
  description = "Governance tags"
  type        = map(string)
  default     = {}
}

variable "subscription_id" {
  description = "Azure Subscription ID (para referencia de managed APIs)"
  type        = string
}

variable "gmail_smtp_user" {
  description = "Cuenta Gmail / Google Workspace para envío SMTP (ej: alertas@mercately.com)"
  type        = string
}

variable "gmail_smtp_app_password" {
  description = "Google App Password de 16 caracteres — generado en myaccount.google.com/apppasswords"
  type        = string
  sensitive   = true
}

variable "telegram_bot_token" {
  description = "Telegram Bot Token para Sev0 alerts"
  type        = string
  sensitive   = true
}

variable "telegram_chat_id" {
  description = "Telegram Chat ID (grupo de alertas Sev0)"
  type        = string
}

variable "slack_webhook_url" {
  description = "Slack Incoming Webhook URL para Sev1 alerts"
  type        = string
  sensitive   = true
}
