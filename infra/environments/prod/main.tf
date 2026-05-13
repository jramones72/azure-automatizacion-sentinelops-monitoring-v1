provider "azurerm" {
  features {}
}

# ================================================================
# 1. REFERENCIAS A INFRAESTRUCTURA EXISTENTE (Brownfield)
# ================================================================
data "azurerm_resource_group" "main" {
  name = var.existing_resource_group_name
}

data "azurerm_virtual_network" "vnet" {
  name                = var.existing_vnet_name
  resource_group_name = data.azurerm_resource_group.main.name
}

data "azurerm_subnet" "snet_data" {
  name                 = var.existing_subnet_data_name
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_resource_group.main.name
}

# ================================================================
# 2. DATOS (Event Hub + Storage)
# ================================================================
module "event_hub" {
  source    = "../../modules/event_hub"
  rg_name   = data.azurerm_resource_group.main.name
  location  = var.location
  tags      = var.tags
  subnet_id = data.azurerm_subnet.snet_data.id
}

module "storage" {
  source    = "../../modules/storage"
  rg_name   = data.azurerm_resource_group.main.name
  location  = var.location
  tags      = var.tags
  subnet_id = data.azurerm_subnet.snet_data.id
}

# ================================================================
# 3. NOTIFICACIONES (Google Workspace + Telegram + Slack)
# ================================================================
module "notifications" {
  source                  = "../../modules/notifications"
  rg_name                 = data.azurerm_resource_group.main.name
  location                = var.location
  tags                    = var.tags
  admin_email             = var.admin_email
  subscription_id         = var.subscription_id
  gmail_smtp_user         = var.gmail_smtp_user
  gmail_smtp_app_password = var.gmail_smtp_app_password
  telegram_bot_token      = var.telegram_bot_token
  telegram_chat_id        = var.telegram_chat_id
  slack_webhook_url       = var.slack_webhook_url
}

# ================================================================
# 4. GOBERNANZA (Budget $200 con alertas 80% y 95%)
# ================================================================
module "governance" {
  source          = "../../modules/governance"
  rg_id           = data.azurerm_resource_group.main.id
  action_group_id = module.notifications.action_group_id
}

# ================================================================
# 5. SEGURIDAD (Key Vault + CMK + Secrets) — ANTES de compute (DES)
# ================================================================
module "key_vault" {
  source                     = "../../modules/key_vault"
  rg_name                    = data.azurerm_resource_group.main.name
  location                   = var.location
  tags                       = var.tags
  tenant_id                  = var.tenant_id
  subnet_id                  = data.azurerm_subnet.snet_data.id
  telegram_bot_token         = var.telegram_bot_token
  slack_webhook_url          = var.slack_webhook_url
  gmail_smtp_app_password    = var.gmail_smtp_app_password
  eventhub_connection_string = module.event_hub.ns_connection_string

  depends_on = [module.event_hub]
}

# ================================================================
# 6. COMPUTE — VMs Vector y Loki
# ================================================================
module "compute" {
  source                 = "../../modules/compute"
  rg_name                = data.azurerm_resource_group.main.name
  location               = var.location
  tags                   = var.tags
  subnet_id              = data.azurerm_subnet.snet_data.id
  ssh_public_key         = var.ssh_public_key
  disk_encryption_set_id = module.key_vault.disk_encryption_set_id

  depends_on = [module.key_vault]
}

# ================================================================
# 6.1 OPTIMIZACIÓN DE COSTOS (FinOps)
# ================================================================
module "cost_optimization" {
  source               = "../../modules/cost_optimization"
  rg_id                = data.azurerm_resource_group.main.id
  storage_account_name = module.storage.st_name
  monthly_budget       = 200.0
  alert_emails         = [var.admin_email]
  action_group_id      = module.notifications.action_group_id
  subscription_id      = var.subscription_id
  location             = var.location
  environment          = "prod"
  vector_vm_id         = module.compute.vector_vm_id
  loki_vm_id           = module.compute.loki_vm_id
  slack_webhook_url    = var.slack_webhook_url
  tags                 = var.tags

  depends_on = [module.storage, module.notifications, module.compute]
}

# ================================================================
# 7. BACKUP (RSV + Política diaria + Inscripción de VMs)
# ================================================================
module "backup" {
  source       = "../../modules/backup"
  rg_name      = data.azurerm_resource_group.main.name
  location     = var.location
  tags         = var.tags
  vector_vm_id = module.compute.vector_vm_id
  loki_vm_id   = module.compute.loki_vm_id
  depends_on   = [module.compute]
}

# ================================================================
# 8. SNAPSHOTS (OS Disk de ambas VMs)
# ================================================================
module "snapshots" {
  source            = "../../modules/snapshots"
  rg_name           = data.azurerm_resource_group.main.name
  location          = var.location
  tags              = var.tags
  vector_os_disk_id = module.compute.vector_os_disk_id
  loki_os_disk_id   = module.compute.loki_os_disk_id
  depends_on        = [module.compute]
}

# ================================================================
# 9. MONITOREO (Alertas Sev0–Sev2)
# ================================================================
module "monitoring" {
  source                = "../../modules/monitoring"
  rg_name               = data.azurerm_resource_group.main.name
  target_resource_id    = module.compute.vector_vm_id
  loki_resource_id      = module.compute.loki_vm_id
  eventhub_namespace_id = module.event_hub.id
  logic_app_id          = module.notifications.logic_app_id
  storage_account_id    = module.storage.st_id
  action_group_id       = module.notifications.action_group_id
  depends_on            = [module.compute, module.notifications]
}
