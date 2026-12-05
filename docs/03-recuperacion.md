# Guía de recuperación

Objetivos: **RPO 24 horas** (respaldo diario) y **RTO 1 hora**.
Cada respaldo genera `db_nexo_<fecha>.sql.gz`, `archivos_nexo_<fecha>.tar.gz` y `sha256_<fecha>.txt` en `/var/backups/nexo`.
No incluyen contraseñas, `db.ini` ni llaves privadas: se recrean con la guía de despliegue.

## 1. Verificar integridad
```bash
sudo bash -c 'cd /var/backups/nexo && sha256sum -c $(ls -t sha256_*.txt | head -1)'
```
Ambos archivos deben mostrar `OK`. Si no, usar el respaldo anterior.

## 2. Restaurar la base de datos
```bash
LATEST_DB=$(sudo bash -c 'ls -t /var/backups/nexo/db_nexo_*.sql.gz | head -1')
sudo mariadb -e "SELECT COUNT(*) FROM nexo_db.detalle_pedido;"          # estado actual
sudo gunzip -c "$LATEST_DB" | sudo mariadb nexo_db
sudo mariadb -e "SELECT COUNT(*) FROM nexo_db.detalle_pedido;"          # debe coincidir con el respaldo
```
En la prueba: 12 filas → borrado (9) → restaurado (12) en 1.35 s.

## 3. Recuperar archivos
```bash
sudo mkdir -p /tmp/restauracion
sudo tar -xzf /var/backups/nexo/archivos_nexo_<fecha>.tar.gz -C /tmp/restauracion srv/nexo/ventas/<archivo>
sudo sha256sum /tmp/restauracion/srv/nexo/ventas/<archivo> /srv/nexo/ventas/<archivo>
sudo cp -a /tmp/restauracion/srv/nexo/ventas/<archivo> /srv/nexo/ventas/
```

## 4. Recuperación total (servidor nuevo)
1. Seguir `docs/01-despliegue.md` hasta el paso 8 (servicios sin datos).
2. Restaurar la base y los archivos (pasos 2 y 3; extraer con `-C /` para volver a las rutas originales).
3. Volver a crear contraseñas, `db.ini`, certificado y llaves WireGuard.
4. Aplicar el firewall y ejecutar `nexo-estado.sh`.

## 5. Fallos comunes
| Síntoma | Acción |
|---|---|
| Apache no responde | `sudo apache2ctl configtest`; `sudo systemctl restart apache2` |
| Catálogo con error de conexión | Revisar `/etc/nexo/db.ini` (dueño `root:www-data`, 640) y el usuario `nexo_lectura` |
| Sin acceso por SSH tras aplicar UFW | Entrar por consola de VirtualBox y reaplicar con la subred correcta |
| Contenedor detenido | `sudo docker start nexo-web`; si el puerto está ocupado, `ss -lntp \| grep 8081` |
| Samba "access denied" | Revisar `valid users`, grupo del usuario y `smbpasswd` |
