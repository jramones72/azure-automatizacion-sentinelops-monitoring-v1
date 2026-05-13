variable "rg_name" {
  description = "Resource Group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "subnet_id" {
  description = "Subnet ID donde se desplegarán las VMs"
  type        = string
}

variable "ssh_public_key" {
  description = "Clave pública SSH para acceso a las VMs (sin contraseñas)"
  type        = string
}

variable "disk_encryption_set_id" {
  description = "ID del Disk Encryption Set para OS Disk (CMK desde Key Vault)"
  type        = string
}

variable "tags" {
  description = "Governance tags"
  type        = map(string)
  default     = {}
}
