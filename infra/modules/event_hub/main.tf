resource "azurerm_eventhub_namespace" "ns" {
  name                = "evhns-obs-prd-eus-001"
  location            = var.location
  resource_group_name = var.rg_name
  sku                 = "Standard"
  capacity            = 1
  auto_inflate_enabled = true
  maximum_throughput_units = 5
  tags                = var.tags
}

resource "azurerm_eventhub" "hub" {
  name                = "logs-hub"
  namespace_name      = azurerm_eventhub_namespace.ns.name
  resource_group_name = var.rg_name
  partition_count     = 2
  message_retention   = 3  # 3 días — tolera caídas de Vector hasta 72h
}

