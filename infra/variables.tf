variable "ambiente" {
  description = "Nombre del ambiente: dev o prod"
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.ambiente)
    error_message = "El ambiente debe ser dev o prod."
  }
}

variable "cidr_vpc" {
  description = "Rango de IPs internas de la VPC del ambiente"
  type        = string
}

variable "dominio" {
  description = "Dominio público del ambiente en DuckDNS"
  type        = string
}
