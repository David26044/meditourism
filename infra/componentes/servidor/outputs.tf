output "ip_publica" {
  description = "IP fija del servidor, la que va en DuckDNS"
  value       = aws_eip.servidor.public_ip
}

output "instancia_id" {
  description = "ID de la EC2, para entrar con Session Manager"
  value       = aws_instance.servidor.id
}

output "rol_despliegue_arn" {
  description = "Rol que asume GitHub Actions para desplegar"
  value       = aws_iam_role.despliegue.arn
}
