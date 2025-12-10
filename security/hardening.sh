#!/usr/bin/env bash
set -euo pipefail

echo "=== HARDENING INICIADO ==="

# 0. Verificar ejecución como root
if [ "$(id -u)" -ne 0 ]; then
  echo "Este script debe ejecutarse como root (usa: sudo $0)"
  exit 1
fi

# Detectar carpeta base del repo (padre de /security)
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/4] Configurando firewall UFW..."

# Asegurarse de que ufw esté instalado
apt-get update -y >/dev/null 2>&1 || true
apt-get install -y ufw >/dev/null 2>&1 || true

# Política por defecto: denegar todo el tráfico entrante, permitir saliente
ufw default deny incoming
ufw default allow outgoing

# Permitir solo SSH (22) y la app web (8080/tcp)
ufw allow 22/tcp
ufw allow 8080/tcp

# Habilitar UFW sin preguntar (no interactivo)
ufw --force enable

echo "[2/4] Endureciendo configuración de SSH..."

# Asegurarse de que el servidor SSH esté instalado
apt-get install -y openssh-server >/dev/null 2>&1 || true

SSHD_CONF="/etc/ssh/sshd_config"

if [ -f "$SSHD_CONF" ]; then
  # Respaldo de configuración actual
  BACKUP="${SSHD_CONF}.backup_$(date +%Y%m%d%H%M%S)"
  cp "$SSHD_CONF" "$BACKUP"

  # Deshabilitar login directo de root:
  # - Si existe la línea, la reemplaza
  # - Si no existe, la agrega al final
  if grep -q "^PermitRootLogin" "$SSHD_CONF"; then
    sed -i 's/^PermitRootLogin .*/PermitRootLogin no/' "$SSHD_CONF"
  else
    echo "PermitRootLogin no" >> "$SSHD_CONF"
  fi

  # Recargar servicio SSH (en Ubuntu normalmente es 'ssh')
  if systemctl status ssh >/dev/null 2>&1; then
    systemctl reload ssh
  elif systemctl status sshd >/dev/null 2>&1; then
    systemctl reload sshd
  fi

  echo "Backup de sshd_config: $BACKUP"
else
  echo "No se encontró $SSHD_CONF; se instaló openssh-server pero no hay archivo para endurecer."
  echo "Puedes crear una config por defecto si es necesario y volver a ejecutar este script."
fi

echo "[3/4] Ajustando permisos de archivos sensibles (principio de mínimo privilegio)..."

# docker-compose de producción
if [ -f /opt/webapp/docker-compose.yml ]; then
  chmod 600 /opt/webapp/docker-compose.yml
fi

# scripts del proyecto (en el repo)
if [ -f "$BASE_DIR/deploy/setup.sh" ]; then
  chmod 700 "$BASE_DIR/deploy/setup.sh"
fi

if [ -f "$BASE_DIR/deploy/docker-compose.yml" ]; then
  chmod 600 "$BASE_DIR/deploy/docker-compose.yml"
fi

if [ -f "$BASE_DIR/security/hardening.sh" ]; then
  chmod 700 "$BASE_DIR/security/hardening.sh"
fi

if [ -f "$BASE_DIR/maintenance/backup.sh" ]; then
  chmod 700 "$BASE_DIR/maintenance/backup.sh"
fi

echo "[4/4] Hardening completado."
echo "=== HARDENING COMPLETADO CORRECTAMENTE ==="
