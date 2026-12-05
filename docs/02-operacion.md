# Guía de operación

## Verificación diaria
```bash
sudo /usr/local/sbin/nexo-estado.sh
```

## Servicios
```bash
systemctl is-active ssh smbd cups mariadb apache2 docker ufw cron wg-quick@wg0
sudo systemctl restart apache2          # reiniciar un servicio
sudo journalctl -u smbd --since "30 min ago" --no-pager | tail
sudo journalctl -p warning --since today --no-pager | tail
sudo ss -lntup                          # puertos en escucha
```

## Usuarios y permisos
```bash
sudo useradd -M -s /usr/sbin/nologin -G ventas <usuario>   # alta
sudo smbpasswd -a <usuario>                                # contraseña SMB
sudo -u <usuario> touch /srv/nexo/ventas/prueba            # probar permisos
```

## Samba y CUPS
```bash
testparm -s | less
sudo cupsdisable PDF; lp -d PDF archivo.txt; lpstat -o; sudo cupsenable PDF   # cola de prueba
```

## Base de datos
```bash
sudo mariadb -e "USE nexo_db; SHOW TABLES;"
sudo mariadb -e "SHOW GRANTS FOR 'nexo_app'@'localhost';"      # no compartir la salida: contiene el hash
```

## Web
```bash
curl -s -H "Host: nexocomercial.test" http://localhost/catalogo.php | head
sudo tail -n 5 /var/log/apache2/nexo_access.log
```

## Firewall
```bash
sudo ufw status numbered
sudo grep -a "UFW BLOCK" /var/log/ufw.log | tail -n 5
sudo /usr/local/sbin/nexo-firewall.sh 192.168.56.0/24          # reaplicar reglas
```

## Contenedor
```bash
sudo docker ps -a --filter name=nexo-web
sudo docker logs --tail 20 nexo-web
sudo docker stop nexo-web && sudo docker start nexo-web && sudo docker restart nexo-web
sudo docker volume inspect nexo-datos
```
El contenedor se publica solo en `127.0.0.1:8081`. No cambiar a `0.0.0.0`: Docker evadiría UFW.

## Respaldos
Automáticos: `/etc/cron.d/nexo-backup` (02:00), archivos en `/var/backups/nexo`, retención de 7 días.
```bash
sudo /usr/local/sbin/nexo-backup.sh
sudo bash -c 'cd /var/backups/nexo && sha256sum -c $(ls -t sha256_*.txt | head -1)'
sudo journalctl -t nexo-backup --no-pager | tail -n 3
```
**RPO 24 h, RTO 1 h.**

## VPN
```bash
sudo wg show
ip -br a show wg0
```
