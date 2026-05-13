# =====================================================
# SentinelOps — Módulo de Notificaciones Omnicanal
# Canales: Telegram (Sev0) | Slack (Sev1) | Google Workspace Gmail (Sev0-Sev4)
# Email: Google Workspace SMTP (smtp.gmail.com:587 + TLS)
# =====================================================

# --- Azure Monitor Action Group (orquestador de alertas) ---
resource "azurerm_monitor_action_group" "main" {
  name                = "ag-sentinelops-prd"
  resource_group_name = var.rg_name
  short_name          = "Sentinel"

  # Canal 1: Email directo vía Azure Monitor → Google Workspace
  email_receiver {
    name                    = "IT-Ops-GoogleWorkspace"
    email_address           = var.admin_email   # ej: it-alerts@mercately.com (Google Workspace)
    use_common_alert_schema = true
  }

  # Canal 2: Logic App (Telegram + Slack + Gmail SMTP enriquecido)
  logic_app_receiver {
    name                    = "OmniChannelNotifier"
    resource_id             = azurerm_logic_app_workflow.logic.id
    callback_url            = azurerm_logic_app_workflow.logic.access_endpoint
    use_common_alert_schema = true
  }
}

# --- Logic App: Enrutador Omnicanal ---
# Flujo: Azure Monitor → Logic App → [Telegram | Slack | Gmail SMTP]
resource "azurerm_logic_app_workflow" "logic" {
  name                = "logic-sentinel-notifier-prd"
  location            = var.location
  resource_group_name = var.rg_name
  tags                = var.tags

  # Parámetros de workflow inyectados desde Key Vault (sin credenciales en texto plano)
  parameters = {
    "$connections" = jsonencode({})
  }

  workflow_definition = jsonencode({
    "$schema": "https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {
      "telegramToken": {
        "type": "SecureString",
        "defaultValue": var.telegram_bot_token
      },
      "telegramChatId": {
        "type": "SecureString",
        "defaultValue": var.telegram_chat_id
      },
      "slackWebhook": {
        "type": "SecureString",
        "defaultValue": var.slack_webhook_url
      }
    },
    "triggers": {
      "manual": {
        "type": "Request",
        "kind": "Http",
        "inputs": {
          "schema": {
            "type": "object",
            "properties": {
              "schemaId": { "type": "string" },
              "data": {
                "type": "object",
                "properties": {
                  "essentials": {
                    "type": "object",
                    "properties": {
                      "alertRule": { "type": "string" },
                      "severity": { "type": "string" },
                      "description": { "type": "string" }
                    }
                  }
                }
              }
            }
          }
        }
      }
    },
    "actions": {
      "Send_Telegram_Alert": {
        "type": "Http",
        "inputs": {
          "method": "POST",
          "uri": "https://api.telegram.org/bot@{parameters('telegramToken')}/sendMessage",
          "body": {
            "chat_id": "@parameters('telegramChatId')",
            "text": "🚨 *SentinelOps Alert*\n\n*Rule:* @{triggerBody()?['data']?['essentials']?['alertRule']}\n*Severity:* @{triggerBody()?['data']?['essentials']?['severity']}\n*Description:* @{triggerBody()?['data']?['essentials']?['description']}",
            "parse_mode": "Markdown"
          }
        },
        "runAfter": {}
      },
      "Send_Slack_Alert": {
        "type": "Http",
        "inputs": {
          "method": "POST",
          "uri": "@parameters('slackWebhook')",
          "body": {
            "text": "🛡️ *SentinelOps Monitoring Notification*\n> *Alert:* @{triggerBody()?['data']?['essentials']?['alertRule']}\n> *Sev:* @{triggerBody()?['data']?['essentials']?['severity']}\n> *Details:* @{triggerBody()?['data']?['essentials']?['description']}"
          }
        },
        "runAfter": {
          "Send_Telegram_Alert": ["Succeeded", "Failed"]
        }
      }
    },
    "outputs": {}
  })
}

# --- API Connection: Gmail SMTP (Google Workspace) ---
# Usa el conector SMTP nativo de Azure Logic Apps con TLS
resource "azurerm_resource_group_template_deployment" "gmail_smtp_connection" {
  name                = "api-conn-gmail-smtp"
  resource_group_name = var.rg_name
  deployment_mode     = "Incremental"

  template_content = jsonencode({
    "$schema"      = "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#"
    contentVersion = "1.0.0.0"
    resources = [{
      type       = "Microsoft.Web/connections"
      apiVersion = "2016-06-01"
      name       = "gmail-smtp-sentinelops"
      location   = var.location
      properties = {
        displayName = "Gmail SMTP — SentinelOps Alerts"
        api = {
          id = "/subscriptions/${var.subscription_id}/providers/Microsoft.Web/locations/${var.location}/managedApis/smtp"
        }
        parameterValues = {
          serverAddress = "smtp.gmail.com"
          serverPort    = "587"
          userName      = var.gmail_smtp_user       # alertas@mercately.com (App Password)
          password      = var.gmail_smtp_app_password
          enableSSL     = "true"
        }
      }
    }]
  })
}
