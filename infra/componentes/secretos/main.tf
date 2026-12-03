locals {
  nombres = toset([
    "POSTGRES_PASSWORD",
    "JWT_SECRET",
    "ADMIN_EMAIL",
    "ADMIN_PASSWORD",
    "SPRING_MAIL_USERNAME",
    "SPRING_MAIL_PASSWORD",
  ])
}

resource "aws_ssm_parameter" "secreto" {
  for_each = local.nombres

  name  = "/meditourism/${var.ambiente}/${each.key}"
  type  = "SecureString"
  value = "CAMBIAR_EN_CONSOLA"

  lifecycle {
    ignore_changes = [value]
  }
}
