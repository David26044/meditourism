output "ip_publica" {
  description = "IP fija del servidor, la que va en DuckDNS"
  value       = module.servidor.ip_publica
}

output "instancia_id" {
  description = "ID de la EC2, para entrar con Session Manager"
  value       = module.servidor.instancia_id
}

output "rol_despliegue_arn" {
  description = "Rol que asume GitHub Actions para desplegar, va en el secreto AWS_ROLE_ARN del environment"
  value       = module.servidor.rol_despliegue_arn
}
