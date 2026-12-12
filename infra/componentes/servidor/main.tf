resource "aws_security_group" "servidor" {
  name        = "meditourism-${var.ambiente}-servidor"
  description = "Firewall del servidor: solo HTTP y HTTPS desde internet"
  vpc_id      = var.vpc_id

  tags = {
    Name = "meditourism-${var.ambiente}-servidor"
  }
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.servidor.id
  description       = "HTTP para el certificado de Caddy y redirigir a HTTPS"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.servidor.id
  description       = "HTTPS hacia la API"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "todo" {
  security_group_id = aws_security_group.servidor.id
  description       = "Salida a internet: imagenes, paquetes, SSM y correo"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_iam_role" "servidor" {
  name = "meditourism-${var.ambiente}-servidor"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.servidor.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_caller_identity" "actual" {}

data "aws_region" "actual" {}

locals {
  otro_ambiente  = var.ambiente == "dev" ? "prod" : "dev"
  rama           = var.ambiente == "prod" ? "main" : "develop"
  arn_parametros = "arn:aws:ssm:${data.aws_region.actual.region}:${data.aws_caller_identity.actual.account_id}:parameter/meditourism"
}

resource "aws_iam_role_policy" "leer_secretos" {
  name = "leer-secretos"
  role = aws_iam_role.servidor.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "LeerSecretosDelAmbiente"
        Effect = "Allow"
        Action = "ssm:GetParametersByPath"
        Resource = [
          "${local.arn_parametros}/${var.ambiente}",
          "${local.arn_parametros}/${var.ambiente}/*",
        ]
      },
      {
        Sid    = "BloquearOtroAmbiente"
        Effect = "Deny"
        Action = "ssm:GetParameter*"
        Resource = [
          "${local.arn_parametros}/${local.otro_ambiente}",
          "${local.arn_parametros}/${local.otro_ambiente}/*",
        ]
      },
    ]
  })
}

resource "aws_iam_instance_profile" "servidor" {
  name = "meditourism-${var.ambiente}-servidor"
  role = aws_iam_role.servidor.name
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-arm64"]
  }
}

resource "aws_instance" "servidor" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t4g.micro"
  subnet_id              = var.subred_id
  vpc_security_group_ids = [aws_security_group.servidor.id]
  iam_instance_profile   = aws_iam_instance_profile.servidor.name
  user_data = templatefile("${path.module}/arranque.sh", {
    ambiente = var.ambiente
    region   = data.aws_region.actual.region
    rama     = local.rama
    dominio  = var.dominio
  })

  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "meditourism-${var.ambiente}"
  }

  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_eip" "servidor" {
  domain   = "vpc"
  instance = aws_instance.servidor.id

  tags = {
    Name = "meditourism-${var.ambiente}"
  }
}

data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

resource "aws_iam_role" "despliegue" {
  name = "meditourism-${var.ambiente}-despliegue"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = data.aws_iam_openid_connect_provider.github.arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:David26044/meditourism:environment:${var.ambiente}"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "despliegue" {
  name = "enviar-comandos"
  role = aws_iam_role.despliegue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnviarComandoAlServidor"
        Effect = "Allow"
        Action = "ssm:SendCommand"
        Resource = [
          aws_instance.servidor.arn,
          "arn:aws:ssm:${data.aws_region.actual.region}::document/AWS-RunShellScript",
        ]
      },
      {
        Sid      = "VerResultadoDelComando"
        Effect   = "Allow"
        Action   = "ssm:GetCommandInvocation"
        Resource = "*"
      },
    ]
  })
}
