#!/usr/bin/env bash
# Respaldo de NexoComercial: base de datos, archivos y configuracion (sin secretos)
set -euo pipefail
DEST=/var/backups/nexo
RETENCION_DIAS=7
STAMP=$(date +%Y%m%d_%H%M%S)
umask 077
mkdir -p "$DEST"
mariadb-dump --single-transaction --routines nexo_db | gzip > "$DEST/db_nexo_$STAMP.sql.gz"
tar -czf "$DEST/archivos_nexo_$STAMP.tar.gz" -C / \
  srv/nexo var/www/nexocomercial etc/samba/smb.conf \
  etc/apache2/sites-available/nexocomercial.conf \
  etc/apache2/sites-available/nexocomercial-ssl.conf
( cd "$DEST" && sha256sum "db_nexo_$STAMP.sql.gz" "archivos_nexo_$STAMP.tar.gz" > "sha256_$STAMP.txt" )
find "$DEST" -type f -mtime +"$RETENCION_DIAS" -delete
logger -t nexo-backup "Respaldo $STAMP completado"
echo "Respaldo $STAMP completado en $DEST"
