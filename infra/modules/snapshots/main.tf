# =====================================================
# SentinelOps — Módulo de Snapshots de Disco
# Copia puntual del OS disk de ambas VMs (nombre estable)
# Retención/ciclo diario: preferir Azure Backup o Policy; ver docs
# =====================================================

resource "azurerm_snapshot" "vector_os_disk" {
  name                = "snap-vector-os-disk"
  location            = var.location
  resource_group_name = var.rg_name
  create_option       = "Copy"
  source_resource_id  = var.vector_os_disk_id

  tags = merge(var.tags, {
    SnapshotType = "OS-Disk-Copy"
    VM           = "vm-vector-prd-eus-001"
    RetainDays   = "7"
  })
}

resource "azurerm_snapshot" "loki_os_disk" {
  name                = "snap-loki-os-disk"
  location            = var.location
  resource_group_name = var.rg_name
  create_option       = "Copy"
  source_resource_id  = var.loki_os_disk_id

  tags = merge(var.tags, {
    SnapshotType = "OS-Disk-Copy"
    VM           = "vm-loki-prd-eus-001"
    RetainDays   = "7"
  })
}
