#!/bin/bash
set -euo pipefail

# Swap de 2 GB: la t4g.micro solo tiene 1 GB de RAM
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo "/swapfile none swap defaults 0 0" >> /etc/fstab

# Docker
dnf install -y docker
systemctl enable --now docker

# Docker Compose (no viene en los repositorios de Amazon Linux)
mkdir -p /usr/local/lib/docker/cli-plugins
curl -fsSL https://github.com/docker/compose/releases/download/v2.39.1/docker-compose-linux-aarch64 \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# Secretos del ambiente: Parameter Store -> /opt/meditourism/.env
mkdir -p /opt/meditourism
cd /opt/meditourism
umask 077

aws ssm get-parameters-by-path \
  --region "${region}" \
  --path "/meditourism/${ambiente}" \
  --with-decryption \
  --query "Parameters[*].[Name,Value]" \
  --output text |
  while IFS=$'\t' read -r nombre valor; do
    echo "$(basename "$nombre")=$valor"
  done > .env

# Configuración del ambiente (no secreta)
cat >> .env <<FIN
SPRING_PROFILES_ACTIVE=${ambiente}
ETIQUETA_IMAGEN=${rama}
DOMINIO=${dominio}
APP_EMAIL_VERIFICATION_URL=https://${dominio}/system/api/auth/verify-email
APP_FRONTEND_RESET_PASSWORD_URL=https://${dominio}/system/api/auth/change-password
COMPOSE_FILE=docker-compose.yml:docker-compose.prod.yml
FIN

# Archivos de la app, tomados de la rama del ambiente
repo=https://raw.githubusercontent.com/David26044/meditourism/${rama}
for archivo in docker-compose.yml docker-compose.prod.yml Caddyfile; do
  curl -fsSL "$repo/$archivo" -o "$archivo"
done

docker compose up -d
