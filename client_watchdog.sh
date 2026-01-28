#!/bin/bash
while true; do
    if ! ip addr show tun0 > /dev/null 2>&1; then
        echo "[!] VPN caída. Reiniciando servicios de red..."
        bash /app/vuelovpn.sh
    fi
    sleep 30
done
