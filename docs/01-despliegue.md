# Guía de despliegue

Requisitos: VM Ubuntu Server LTS (2 vCPU, 2 GB RAM, 30 GB), adaptador 1 NAT y adaptador 2 Host-only.
Ejecutar como usuario con `sudo`. **Las contraseñas se escriben con `read -s`; no se guardan en archivos del repositorio.**

## 1. Sistema base
```bash
sudo hostnamectl set-hostname srv-nexo
sudo timedatectl set-timezone America/Mexico_City
sudo apt update && sudo apt -y upgrade
sudo apt install -y openssh-server samba cups printer-driver-cups-pdf mariadb-server \
     apache2 php libapache2-mod-php php-mysql docker.io ufw wireguard
sudo systemctl enable --now ssh smbd cups mariadb apache2 docker
```

## 2. Red administrativa (host-only)
Editar el archivo de `/etc/netplan/` con el fragmento de `configs/netplan-enp0s8.yaml.example`, `chmod 600` y:
```bash
sudo netplan try
ip -br a     # enp0s8 con 192.168.56.10/24
```

## 3. Usuarios, grupos y directorios
```bash
sudo groupadd ti; sudo groupadd ventas; sudo groupadd gerencia
sudo useradd -M -s /usr/sbin/nologin -G ti tecnico
sudo useradd -M -s /usr/sbin/nologin -G ventas ana
sudo useradd -M -s /usr/sbin/nologin -G ventas luis
sudo useradd -M -s /usr/sbin/nologin -G gerencia marta
sudo mkdir -p /srv/nexo/{ventas,gerencia,publico}
sudo chown root:ventas /srv/nexo/ventas;  sudo chown root:gerencia /srv/nexo/gerencia; sudo chown root:ti /srv/nexo/publico
sudo chmod 2770 /srv/nexo/ventas /srv/nexo/gerencia; sudo chmod 2775 /srv/nexo/publico
```
Verificar con `sudo -u ana touch /srv/nexo/ventas/x` (permitido) y `sudo -u marta ls /srv/nexo/ventas` (denegado).

## 4. Samba
```bash
sudo cp /etc/samba/smb.conf /etc/samba/smb.conf.bak
sudo sed -i '/^\[global\]/a\   smb ports = 445' /etc/samba/smb.conf
sudo bash -c 'cat configs/smb-nexo.conf.example >> /etc/samba/smb.conf'
testparm -s | head -40
for u in tecnico ana luis marta; do sudo smbpasswd -a $u; done    # contraseña SMB propia de cada usuario
sudo systemctl restart smbd
```

## 5. CUPS (impresora virtual PDF)
```bash
sudo systemctl enable --now cups
lpstat -p -d          # la cola PDF debe aparecer; los trabajos salen en ~/PDF
```

## 6. MariaDB
```bash
sudo mariadb < database/schema.sql
sudo mariadb < database/seed.sql
read -s -p "Password nexo_admin: " ADM_PW; echo
read -s -p "Password nexo_app: " APP_PW; echo
read -s -p "Password nexo_lectura: " RO_PW; echo
sudo mariadb <<SQL
CREATE USER 'nexo_admin'@'localhost'   IDENTIFIED BY '$ADM_PW';
CREATE USER 'nexo_app'@'localhost'     IDENTIFIED BY '$APP_PW';
CREATE USER 'nexo_lectura'@'localhost' IDENTIFIED BY '$RO_PW';
GRANT ALL PRIVILEGES ON nexo_db.* TO 'nexo_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE ON nexo_db.* TO 'nexo_app'@'localhost';
GRANT SELECT ON nexo_db.* TO 'nexo_lectura'@'localhost';
FLUSH PRIVILEGES;
SQL
sudo mkdir -p /etc/nexo
sudo tee /etc/nexo/db.ini >/dev/null <<INI
host=localhost
db=nexo_db
user=nexo_lectura
pass=$RO_PW
INI
unset ADM_PW APP_PW RO_PW
sudo chown root:www-data /etc/nexo/db.ini && sudo chmod 640 /etc/nexo/db.ini
sudo ss -lntp | grep 3306        # debe escuchar solo en 127.0.0.1
```
Las tres contraseñas deben ser distintas entre sí.

## 7. Apache, host virtual y HTTPS
```bash
sudo mkdir -p /var/www/nexocomercial
sudo cp configs/index.html configs/catalogo.php /var/www/nexocomercial/
sudo chown -R root:www-data /var/www/nexocomercial && sudo chmod -R 750 /var/www/nexocomercial
sudo cp configs/nexocomercial.conf configs/nexocomercial-ssl.conf /etc/apache2/sites-available/
sudo mkdir -p /etc/ssl/nexo
sudo openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /etc/ssl/nexo/nexocomercial.key -out /etc/ssl/nexo/nexocomercial.crt \
  -subj "/C=MX/ST=Aguascalientes/O=NexoComercial/CN=nexocomercial.test" \
  -addext "subjectAltName=DNS:nexocomercial.test,DNS:www.nexocomercial.test"
sudo chmod 600 /etc/ssl/nexo/nexocomercial.key
echo "ServerName srv-nexo" | sudo tee /etc/apache2/conf-available/servername.conf
sudo a2enconf servername; sudo a2enmod ssl proxy proxy_http
sudo a2ensite nexocomercial nexocomercial-ssl
sudo apache2ctl configtest && sudo systemctl restart apache2
```

## 8. Contenedor Docker e integración con Apache
```bash
cd docker
sudo docker build -t nexo-portal:1.0 .
sudo docker network create nexo-net
sudo docker volume create nexo-datos
sudo docker run -d --name nexo-web --network nexo-net -p 127.0.0.1:8081:80 \
  -v nexo-datos:/usr/share/nginx/html/datos --restart unless-stopped nexo-portal:1.0
cd ..
sudo cp configs/nexo-portal-interno.conf /etc/apache2/conf-available/
sudo a2enconf nexo-portal-interno && sudo apache2ctl configtest && sudo systemctl reload apache2
```

## 9. VPN WireGuard (servidor)
```bash
sudo bash -c 'umask 077; wg genkey | tee /etc/wireguard/server.key | wg pubkey > /etc/wireguard/server.pub'
```
Crear `/etc/wireguard/wg0.conf` con `configs/wg0.conf.example`, sustituyendo `<CLAVE_PRIVADA_SERVIDOR>` con el contenido de
`server.key` y `<CLAVE_PUBLICA_CLIENTE>` con la clave pública que genere el cliente (la llave privada del cliente nunca debe pasar por el servidor).
```bash
sudo chmod 600 /etc/wireguard/wg0.conf
sudo systemctl enable --now wg-quick@wg0
```

## 10. Scripts, respaldo y firewall
```bash
sudo cp scripts/nexo-*.sh /usr/local/sbin/ && sudo chmod 750 /usr/local/sbin/nexo-*.sh
sudo cp configs/nexo-backup.cron /etc/cron.d/nexo-backup && sudo chmod 644 /etc/cron.d/nexo-backup
sudo /usr/local/sbin/nexo-backup.sh
sudo /usr/local/sbin/nexo-firewall.sh 192.168.56.0/24   # activar al final; verifica antes que tu SSH venga de una subred permitida
```

## 11. Verificación
```bash
sudo /usr/local/sbin/nexo-estado.sh
```
Debe mostrar servicios `active`, firewall activo y códigos web `200` (HTTP, HTTPS, catálogo y contenedor).
