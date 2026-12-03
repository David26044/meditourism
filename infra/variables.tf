variable "ambiente" {
  description = "Nombre del ambiente: qa o prod"
  type        = string

  validation {
    condition     = contains(["qa", "prod"], var.ambiente)
    error_message = "El ambiente debe ser qa o prod."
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
