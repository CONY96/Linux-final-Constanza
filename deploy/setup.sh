#!/usr/bin/env bash
set -euo pipefail

echo "=== SETUP INICIADO ==="

# 1. Verificar que el script se ejecute como root
if [ "$(id -u)" -ne 0 ]; then
  echo "Este script debe ejecutarse como root (usa: sudo $0)"
  exit 1
fi

# 2. Actualizar índices e instalar paquetes base
echo "[1/6] Actualizando repositorios e instalando paquetes base..."
apt-get update -y

# git, curl y ufw
apt-get install -y git curl ufw

# motor docker
apt-get install -y docker.io

# docker compose (intentamos plugin v2, si no está, usamos docker-compose clásico)
if ! apt-get install -y docker-compose-plugin; then
  echo "docker-compose-plugin no disponible, instalando docker-compose clásico..."
  apt-get install -y docker-compose
fi

# Habilitar y arrancar el servicio de Docker
echo "[2/6] Habilitando y arrancando el servicio docker..."
systemctl enable --now docker

# 3. Estructura de directorios
echo "[3/6] Creando estructura de directorios /opt/webapp/html ..."
mkdir -p /opt/webapp/html

# 4. Descargar docker-compose.yml en la ruta de trabajo (/opt/webapp)
echo "[4/6] Descargando docker-compose.yml..."
cd /opt/webapp

curl -fsSL \
  "https://gist.githubusercontent.com/DarkestAbed/0c1cee748bb9e3b22f89efe1933bf125/raw/5801164c0a6e4df7d8ced00122c76895997127a2/docker-compose.yml" \
  -o docker-compose.yml

# 5. Crear index.html en el volumen mapeado
echo "[5/6] Creando /opt/webapp/html/index.html ..."
cat > /opt/webapp/html/index.html <<'EOF'
<!DOCTYPE html>
<html lang="es">
  <head>
    <meta charset="UTF-8">
    <title>TechSolutions - Servidor Seguro</title>
  </head>
  <body>
    <h1>Servidor Seguro Propiedad de Constanza Alarcon Acceso Restringido</h1>
  </body>
</html>
EOF

# 6. Gestión de identidad: usuario sysadmin en grupo docker
echo "[6/6] Creando usuario sysadmin (si no existe) y agregándolo al grupo docker..."

if ! id sysadmin >/dev/null 2>&1; then
  useradd -m -s /bin/bash sysadmin
fi

usermod -aG docker sysadmin

echo "=== SETUP COMPLETADO CORRECTAMENTE ==="
echo "Ruta de trabajo de la app: /opt/webapp"
echo "Archivo docker-compose.yml: /opt/webapp/docker-compose.yml"
echo "Contenido web: /opt/webapp/html/index.html"
