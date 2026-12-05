#!/usr/bin/env bash
# Firewall UFW de NexoComercial: politica restrictiva y puertos necesarios
# Uso: sudo ./nexo-firewall.sh [RED_ADMIN]   ej. 192.168.56.0/24
set -euo pipefail
NAT="10.0.2.0/24"
RED="${1:-}"
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw logging low
ufw allow from "$NAT" to any port 22 proto tcp comment 'SSH administracion (NAT lab)'
ufw allow from "$NAT" to any port 445 proto tcp comment 'Samba (NAT lab)'
if [ -n "$RED" ]; then
  ufw allow from "$RED" to any port 22 proto tcp comment 'SSH red administrativa'
  ufw allow from "$RED" to any port 445 proto tcp comment 'Samba red local'
fi
ufw allow 51820/udp comment 'VPN WireGuard'
ufw allow from 10.8.0.0/24 to any port 22 proto tcp comment 'SSH por VPN'
ufw allow 80/tcp comment 'HTTP'
ufw allow 443/tcp comment 'HTTPS'
ufw --force enable
ufw status numbered
