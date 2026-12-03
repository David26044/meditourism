variable "ambiente" {
  description = "Nombre del ambiente, se usa en los nombres de los recursos"
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC donde se crea el firewall del servidor"
  type        = string
}

variable "subred_id" {
  description = "ID de la subred pública donde se crea el servidor"
  type        = string
}

variable "dominio" {
  description = "Dominio público del ambiente, el que usa Caddy para el certificado"
  type        = string
}
