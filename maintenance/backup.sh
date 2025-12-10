#!/usr/bin/env bash
set -euo pipefail

echo "=== BACKUP INICIADO ==="

# Directorio origen (contenido web estático)
SRC_DIR="/opt/webapp/html"

# Directorio local de respaldo
LOCAL_BACKUP_DIR="/var/backups/webapp"

# Timestamp para versionado
TIMESTAMP="$(date +'%Y-%m-%d_%H%M')"
BACKUP_NAME="backup_web_${TIMESTAMP}.tar.gz"

# Ruta temporal donde se genera el archivo
TMP_BACKUP="/tmp/${BACKUP_NAME}"

echo "[1/4] Verificando directorio origen (${SRC_DIR})..."
if [ ! -d "${SRC_DIR}" ]; then
  echo "ERROR: El directorio ${SRC_DIR} no existe."
  exit 1
fi

echo "[2/4] Creando archivo comprimido ${TMP_BACKUP}..."
# -C para que dentro del tar no vaya la ruta absoluta, solo el contenido
tar -czf "${TMP_BACKUP}" -C "${SRC_DIR}" .

echo "[3/4] Sincronizando backup a directorio local (${LOCAL_BACKUP_DIR}) con rsync..."
mkdir -p "${LOCAL_BACKUP_DIR}"
rsync -av "${TMP_BACKUP}" "${LOCAL_BACKUP_DIR}/"

# Ejemplo de destino remoto (académico)
REMOTE_TARGET="backup@localhost:/var/backups/webapp/"

echo "[4/4] Intentando transferencia remota con scp a ${REMOTE_TARGET}..."
if scp "${TMP_BACKUP}" "${REMOTE_TARGET}"; then
  echo "Copia remota exitosa."
else
  RC=$?
  echo "ADVERTENCIA: scp falló con código de salida ${RC} (esperado en laboratorio si no existe el host/usuario)."
fi

echo "=== BACKUP COMPLETADO ==="
echo "Archivo generado: ${TMP_BACKUP}"
echo "Copia local en: ${LOCAL_BACKUP_DIR}/${BACKUP_NAME}"
