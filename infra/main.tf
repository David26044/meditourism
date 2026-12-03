module "red" {
  source = "./componentes/red"

  ambiente = var.ambiente
  cidr_vpc = var.cidr_vpc
}

module "secretos" {
  source = "./componentes/secretos"

  ambiente = var.ambiente
}

module "servidor" {
  source = "./componentes/servidor"

  ambiente  = var.ambiente
  vpc_id    = module.red.vpc_id
  subred_id = module.red.subred_publica_id
  dominio   = var.dominio
}
