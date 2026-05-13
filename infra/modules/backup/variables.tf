variable "rg_name" {
  description = "ES: Nombre del Resource Group | EN: Resource Group name"
  type        = string
}

variable "location" {
  description = "ES: Región de Azure | EN: Azure region"
  type        = string
  default     = "eastus"
}

variable "tags" {
  description = "ES: Etiquetas de gobernanza | EN: Governance tags"
  type        = map(string)
  default     = {}
}

variable "vector_vm_id" {
  description = "ES: ID de la VM de Vector Aggregator para backup | EN: Vector VM resource ID for backup enrollment"
  type        = string
}

variable "loki_vm_id" {
  description = "ES: ID de la VM de Loki para backup | EN: Loki VM resource ID for backup enrollment"
  type        = string
}
