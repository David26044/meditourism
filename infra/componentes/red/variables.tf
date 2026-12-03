variable "ambiente" {
  description = "Nombre del ambiente, se usa en los nombres de los recursos"
  type        = string
}

variable "cidr_vpc" {
  description = "Rango de IPs internas de la VPC, por ejemplo 10.0.0.0/16"
  type        = string
}
