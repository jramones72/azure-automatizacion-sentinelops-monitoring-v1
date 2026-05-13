# =====================================================
# SentinelOps — Módulo Compute
# Crea las VMs de Vector Aggregator y Loki Ingestor
# OS: Ubuntu 22.04 LTS | Managed Identity habilitada
# OS Disk: Encriptado con CMK (Disk Encryption Set)
# =====================================================

# --- VM 1: Vector Aggregator (colector y transformador de logs) ---
resource "azurerm_network_interface" "vector" {
  name                = "nic-vector-prd-eus-001"
  location            = var.location
  resource_group_name = var.rg_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

resource "azurerm_linux_virtual_machine" "vector" {
  name                  = "vm-vector-prd-eus-001"
  resource_group_name   = var.rg_name
  location              = var.location
  size                  = "Standard_B2s"  # 2 vCPU, 4GB RAM — $30.37/mes
  admin_username        = "adminops"
  network_interface_ids = [azurerm_network_interface.vector.id]

  # Sin contraseña — solo SSH Key (Zero Credentials)
  admin_ssh_key {
    username   = "adminops"
    public_key = var.ssh_public_key
  }

  # OS: Ubuntu 22.04 LTS
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # OS Disk: SSD Premium con Encryption CMK
  os_disk {
    name                   = "osdisk-vector-prd-001"
    caching                = "ReadWrite"
    storage_account_type   = "Premium_LRS"
    disk_encryption_set_id = var.disk_encryption_set_id  # CMK desde Key Vault
  }

  # Managed Identity: permite acceder al Key Vault sin credenciales
  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

data "azurerm_managed_disk" "vector_os" {
  name                = azurerm_linux_virtual_machine.vector.os_disk[0].name
  resource_group_name = var.rg_name
  depends_on          = [azurerm_linux_virtual_machine.vector]
}

# --- VM 2: Loki Ingestor (almacenamiento e indexación de logs) ---
resource "azurerm_network_interface" "loki" {
  name                = "nic-loki-prd-eus-001"
  location            = var.location
  resource_group_name = var.rg_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

resource "azurerm_linux_virtual_machine" "loki" {
  name                  = "vm-loki-prd-eus-001"
  resource_group_name   = var.rg_name
  location              = var.location
  size                  = "Standard_B2ms"  # 2 vCPU, 8GB RAM — $60.74/mes
  admin_username        = "adminops"
  network_interface_ids = [azurerm_network_interface.loki.id]

  admin_ssh_key {
    username   = "adminops"
    public_key = var.ssh_public_key
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    name                   = "osdisk-loki-prd-001"
    caching                = "ReadWrite"
    storage_account_type   = "Premium_LRS"
    disk_encryption_set_id = var.disk_encryption_set_id
  }

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

data "azurerm_managed_disk" "loki_os" {
  name                = azurerm_linux_virtual_machine.loki.os_disk[0].name
  resource_group_name = var.rg_name
  depends_on          = [azurerm_linux_virtual_machine.loki]
}
