#!/usr/bin/env bash
# Verificacion rapida de NexoComercial (no usa contrasenas)
echo "== Servicios =="
for s in ssh smbd cups mariadb apache2 docker ufw cron wg-quick@wg0; do
  printf "%-14s %s\n" "$s" "$(systemctl is-active $s)"
done
echo "== Firewall =="; sudo ufw status | head -3
echo "== Puertos de los servicios =="
sudo ss -lntup | grep -E ':(22|80|443|445|631|3306|8081|51820) ' | awk '{print $1, $5}'
echo "== Web =="
curl -s -o /dev/null -w "HTTP sitio:  %{http_code}\n" -H "Host: nexocomercial.test" http://localhost/
curl -sk --resolve nexocomercial.test:443:127.0.0.1 -o /dev/null -w "HTTPS sitio: %{http_code}\n" https://nexocomercial.test/
curl -s -o /dev/null -w "Catalogo:    %{http_code}\n" -H "Host: nexocomercial.test" http://localhost/catalogo.php
curl -s -o /dev/null -w "Contenedor:  %{http_code}\n" http://127.0.0.1:8081/
echo "== Base de datos =="
sudo mariadb -N -e "SELECT CONCAT('clientes=',(SELECT COUNT(*) FROM nexo_db.clientes),' productos=',(SELECT COUNT(*) FROM nexo_db.productos),' pedidos=',(SELECT COUNT(*) FROM nexo_db.pedidos))"
echo "== Contenedores =="; sudo docker ps --format "{{.Names}} | {{.Status}} | {{.Ports}}"
echo "== Respaldo =="
sudo bash -c 'ls -t /var/backups/nexo/db_nexo_*.sql.gz | head -1'
tail -n 1 /etc/cron.d/nexo-backup
