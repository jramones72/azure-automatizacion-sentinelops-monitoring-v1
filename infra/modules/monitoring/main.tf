# =====================================================
# SentinelOps — Módulo de Monitoreo Completo
# 10 Alertas de Cobertura Total (Sev0 - Sev3)
# =====================================================

# --- ALERTA 1: Sev0 — VM Caída (Heartbeat) ---
resource "azurerm_monitor_metric_alert" "vm_heartbeat" {
  name                = "Sev0-VM-Down"
  resource_group_name = var.rg_name
  scopes              = [var.target_resource_id]
  severity            = 0
  description         = "VM no disponible: VmAvailabilityMetric < 1 por más de 5 min"
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "VmAvailabilityMetric"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 1
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 2: Sev1 — CPU Saturada ---
resource "azurerm_monitor_metric_alert" "vm_cpu" {
  name                = "Sev1-CPU-Saturated"
  resource_group_name = var.rg_name
  scopes              = [var.target_resource_id]
  severity            = 1
  description         = "CPU > 90% por 10 min sostenido"
  frequency           = "PT1M"
  window_size         = "PT10M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 90
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 3: Sev1 — Memoria Disponible Baja ---
resource "azurerm_monitor_metric_alert" "vm_memory" {
  name                = "Sev1-Memory-Low"
  resource_group_name = var.rg_name
  scopes              = [var.target_resource_id]
  severity            = 1
  description         = "Memoria disponible < 500 MB — Riesgo de OOM"
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Available Memory Bytes"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 524288000 # 500 MB en bytes
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 4: Sev1 — Disco OS Saturado ---
resource "azurerm_monitor_metric_alert" "vm_disk" {
  name                = "Sev1-Disk-IOPS-High"
  resource_group_name = var.rg_name
  scopes              = [var.target_resource_id]
  severity            = 1
  description         = "IOPS del disco OS > 85% — Riesgo de saturación"
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "OS Disk IOPS Consumed Percentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 85
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 5: Sev0 — VM Loki Caída ---
resource "azurerm_monitor_metric_alert" "loki_vm_heartbeat" {
  name                = "Sev0-Loki-VM-Down"
  resource_group_name = var.rg_name
  scopes              = [var.loki_resource_id]
  severity            = 0
  description         = "VM de Loki no disponible — Pérdida de indexación de logs"
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "VmAvailabilityMetric"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 1
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 6: Sev2 — Event Hub Throttling ---
resource "azurerm_monitor_metric_alert" "eventhub_throttle" {
  name                = "Sev2-EventHub-Throttling"
  resource_group_name = var.rg_name
  scopes              = [var.eventhub_namespace_id]
  severity            = 2
  description         = "Event Hub está rechazando mensajes (ThrottledRequests > 0)"
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.EventHub/namespaces"
    metric_name      = "ThrottledRequests"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 0
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 7: Sev1 — Logic App con Ejecuciones Fallidas ---
resource "azurerm_monitor_metric_alert" "logicapp_failed" {
  name                = "Sev1-LogicApp-RunsFailed"
  resource_group_name = var.rg_name
  scopes              = [var.logic_app_id]
  severity            = 1
  description         = "Logic App de notificaciones tiene ejecuciones fallidas"
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Logic/workflows"
    metric_name      = "RunsFailed"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 0
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 8: Sev2 — Storage Egress Alto ---
resource "azurerm_monitor_metric_alert" "storage_egress" {
  name                = "Sev2-Storage-Egress-High"
  resource_group_name = var.rg_name
  scopes              = [var.storage_account_id]
  severity            = 2
  description         = "Egress de Blob Storage > 5 GB en 1h — Posible exfiltración o mal uso"
  frequency           = "PT5M"
  window_size         = "PT1H"

  criteria {
    metric_namespace = "Microsoft.Storage/storageAccounts"
    metric_name      = "Egress"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 5368709120 # 5 GB en bytes
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 9: Sev1 — Vector Process Health (Proxy Metric) ---
resource "azurerm_monitor_metric_alert" "vector_process_health" {
  name                = "Sev1-Vector-Process-Health"
  resource_group_name = var.rg_name
  scopes              = [var.target_resource_id]
  severity            = 1
  description         = "Posible problema con proceso Vector - actividad de disco muy baja"
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Disk Read Bytes/sec"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 1024  # 1 KB/s - indicador proxy de proceso inactivo
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 10: Sev1 — Loki Process Health (Proxy Metric) ---
resource "azurerm_monitor_metric_alert" "loki_process_health" {
  name                = "Sev1-Loki-Process-Health"
  resource_group_name = var.rg_name
  scopes              = [var.loki_resource_id]
  severity            = 1
  description         = "Posible problema con proceso Loki - actividad de disco muy baja"
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Disk Write Bytes/sec"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 1024  # 1 KB/s - indicador proxy de proceso inactivo
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 11: Sev2 — Vector Log Pipeline Stalled ---
resource "azurerm_monitor_metric_alert" "vector_log_stalled" {
  name                = "Sev2-Vector-Log-Pipeline-Stalled"
  resource_group_name = var.rg_name
  scopes              = [var.target_resource_id]
  severity            = 2
  description         = "Pipeline de logs posiblemente detenido - sin actividad de red saliente"
  frequency           = "PT10M"
  window_size         = "PT30M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Network Out Total"
    aggregation      = "Total"
    operator         = "LessThan"
    threshold        = 10240  # 10 KB en 30 min - indicador de pipeline detenido
  }

  action { action_group_id = var.action_group_id }
}

# --- ALERTA 12: Sev2 — Loki Storage Growth Anomaly ---
resource "azurerm_monitor_metric_alert" "loki_storage_anomaly" {
  name                = "Sev2-Loki-Storage-Growth-Anomaly"
  resource_group_name = var.rg_name
  scopes              = [var.loki_resource_id]
  severity            = 2
  description         = "Crecimiento anómalo de almacenamiento en Loki - posible fuga o ataque"
  frequency           = "PT5M"
  window_size         = "PT1H"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Disk Write Bytes/sec"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 10485760  # 10 MB/s sostenido por 1h - crecimiento anómalo
  }

  action { action_group_id = var.action_group_id }
}

# Nota: Para monitoreo más preciso de procesos específicos (Vector/Loki),
# se recomienda implementar Azure Monitor Agent (AMA) y métricas personalizadas.
# Estas alertas usan métricas proxy de VM como indicadores de salud del proceso.