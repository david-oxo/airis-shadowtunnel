#!/bin/bash
source ./airis_config.env
echo -e "\033[0;34m=== AIRIS SHADOWTUNNEL v$VERSION ===\033[0m"
echo "1) DESPLEGAR CLIENTE (Raspberry de viaje)"
echo "2) DESPLEGAR SERVIDOR (Casa / VPS)"
echo "3) DESTRUIR / RESET (Limpiar todo)"
echo "4) LOGS DEL SISTEMA"
read -p "Opción: " opt

case $opt in
    1) docker-compose up -d --build airis-client ;;
    2) docker-compose up -d airis-server ;;
    3) docker-compose down ;;
    4) 
        read -p "¿Ver logs de (c)liente o (s)ervidor?: " logopt
        [ "$logopt" == "c" ] && docker logs -f airis-shadow-client
        [ "$logopt" == "s" ] && docker logs -f airis-shadow-server
        ;;
esac
