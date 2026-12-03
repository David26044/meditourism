terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.74"
    }
  }
}

provider "aws" {
  region = "us-east-2"

  default_tags {
    tags = {
      Proyecto = "meditourism"
      Gestion  = "terraform"
      Ambiente = var.ambiente
    }
  }
}
