variable "rg_name" {
  description = "Resource Group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "vector_os_disk_id" {
  description = "Resource ID of the Vector VM OS disk to snapshot"
  type        = string
}

variable "loki_os_disk_id" {
  description = "Resource ID of the Loki VM OS disk to snapshot"
  type        = string
}

variable "tags" {
  description = "Governance tags"
  type        = map(string)
  default     = {}
}
