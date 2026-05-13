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

variable "subnet_id" {
  description = "ES: ID de la Subnet para Private Endpoint | EN: Subnet ID for Private Endpoint"
  type        = string
}
