output "vpc_id" {
  description = "ID de la VPC del ambiente"
  value       = aws_vpc.principal.id
}

output "subred_publica_id" {
  description = "ID de la subred pública donde vive el servidor"
  value       = aws_subnet.publica.id
}
