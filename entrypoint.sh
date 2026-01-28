#!/bin/bash
source /app/airis_config.env
echo "=== Iniciando Airis ShadowTunnel v$VERSION ==="

# Sincronización de hora
sudo date -s "$(curl -sI google.com | grep -i '^date:' | cut -d' ' -f3-6)Z" || true

# Iniciar procesos en segundo plano
python3 /app/router_manager.py &
bash /app/client_watchdog.sh &

# Iniciar Panel Web
echo "[*] Panel de control activo en puerto $AIRIS_PANEL_PORT"
cd /app/server_ui && node app.js
