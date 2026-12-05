# nexo-infra: infraestructura de servidores para NexoComercial

Proyecto integrador final de **Administración de Servidores** (Universidad Tecnológica de Aguascalientes).
Autor: Israel Rodríguez Rivera. Profesor: Froylan Alonso Pérez Alanís.

Una sola VM Ubuntu Server (`srv-nexo`) integra archivos (Samba), impresión (CUPS), base de datos (MariaDB),
web (Apache, host virtual y HTTPS de prueba), respaldos, firewall (UFW), VPN (WireGuard) y un contenedor Docker.

> **Este repositorio no contiene secretos.** Las contraseñas, llaves privadas y certificados se crean en cada
> instalación y están excluidos por `.gitignore`. Los archivos `*.example` llevan marcadores `<...>`.

## Arquitectura

| Elemento | Valor |
|---|---|
| SO / VM | Ubuntu Server 26.04.1 LTS en VirtualBox, 2 vCPU, ~2 GB RAM, 30 GB |
| Red NAT | 10.0.2.0/24 (reenvíos 2222→22, 8080→80, 8000→8000, 8443→443) |
| Red administrativa | Host-only 192.168.56.0/24, servidor 192.168.56.10 (netplan) |
| VPN | WireGuard `wg0` 10.8.0.1/24, 51820/udp, cliente propuesto 10.8.0.2/32 |
| Áreas / usuarios | `ti` (tecnico), `ventas` (ana, luis), `gerencia` (marta) |

| Servicio | Puerto | Escucha / acceso |
|---|---|---|
| SSH | 22/tcp | subredes 10.0.2.0/24, 192.168.56.0/24, 10.8.0.0/24 |
| Samba | 445/tcp | subredes 10.0.2.0/24, 192.168.56.0/24 |
| Apache HTTP/HTTPS | 80, 443/tcp | cualquier origen |
| WireGuard | 51820/udp | cualquier origen (autenticado por clave) |
| MariaDB | 3306/tcp | solo 127.0.0.1 |
| CUPS | 631/tcp | solo 127.0.0.1 |
| Contenedor `nexo-web` | 8081/tcp | solo 127.0.0.1; expuesto por Apache en `/portal-interno/` |

## Estructura

```
scripts/    nexo-firewall.sh, nexo-backup.sh, nexo-estado.sh
database/   schema.sql, seed.sql, users.sql.example
docker/     Dockerfile, index.html
configs/    Apache (vhosts, proxy), Samba, cron, netplan, WireGuard y db.ini de ejemplo, sitio web
docs/       01-despliegue.md, 02-operacion.md, 03-recuperacion.md
tests/      matriz-pruebas.md (P01 a P10)
```

## Inicio rápido

```bash
git clone <URL-del-repositorio> && cd nexo-infra
# Seguir docs/01-despliegue.md en orden. Al terminar:
sudo cp scripts/nexo-*.sh /usr/local/sbin/ && sudo chmod 750 /usr/local/sbin/nexo-*.sh
sudo /usr/local/sbin/nexo-estado.sh      # verificación en una pantalla
```

## Documentación

- [Guía de despliegue](docs/01-despliegue.md)
- [Guía de operación](docs/02-operacion.md)
- [Guía de recuperación](docs/03-recuperacion.md)
- [Matriz de pruebas P01–P10](tests/matriz-pruebas.md)

## Decisiones de seguridad

- Mínimo privilegio: un grupo por área, directorios `2770` (setgid) y usuarios con shell `nologin`.
- UFW con política `deny incoming / allow outgoing` y reglas por subred.
- Docker modifica `iptables` y puede saltarse UFW; por eso el contenedor se publica solo en `127.0.0.1` y se expone mediante Apache con `Require ip`.
- La aplicación web usa un usuario de MariaDB de solo lectura; sus credenciales están en `/etc/nexo/db.ini` (`root:www-data`, 640).
- Los respaldos no incluyen contraseñas, `db.ini` ni la llave privada del certificado.
