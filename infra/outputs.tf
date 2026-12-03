output "ip_publica" {
  description = "IP fija del servidor, la que va en DuckDNS"
  value       = module.servidor.ip_publica
}

output "instancia_id" {
  description = "ID de la EC2, para entrar con Session Manager"
  value       = module.servidor.instancia_id
}
