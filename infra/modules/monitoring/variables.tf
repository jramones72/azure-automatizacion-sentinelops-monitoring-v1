variable "rg_name" {
  description = "ES: Nombre del Resource Group | EN: Resource Group name"
  type        = string
}

variable "location" {
  description = "ES: Región de Azure | EN: Azure region"
  type        = string
  default     = "eastus"
}

variable "target_resource_id" {
  description = "ES: ID de la VM Vector a monitorear | EN: Vector VM resource ID"
  type        = string
}

variable "loki_resource_id" {
  description = "ES: ID de la VM de Loki | EN: Loki VM resource ID"
  type        = string
}

variable "eventhub_namespace_id" {
  description = "ES: ID del Event Hub Namespace | EN: Event Hub Namespace resource ID"
  type        = string
}

variable "logic_app_id" {
  description = "ES: ID de la Logic App | EN: Logic App workflow resource ID"
  type        = string
}

variable "storage_account_id" {
  description = "ES: ID del Storage Account | EN: Storage Account resource ID"
  type        = string
}

variable "action_group_id" {
  description = "ES: ID del Action Group para alertas | EN: Action Group ID for alerts"
  type        = string
}

