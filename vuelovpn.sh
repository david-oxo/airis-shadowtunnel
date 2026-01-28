#!/bin/bash
source /app/airis_config.env

# Anti-Conflict
WAN_IFACE=$(ls /sys/class/net | grep -E "^wlan|^wlx" | grep -v "$AIRIS_INTERNAL_IFACE" | head -n 1)
WAN_IP=$(ip -4 addr show $WAN_IFACE | grep -oP '(?<=inet\s)\d+(\.\d+){2}' | head -n 1)
if [ "$WAN_IP" == "10.0.0" ]; then
    ip addr flush dev $AIRIS_INTERNAL_IFACE
    ip addr add 172.16.0.1/24 dev $AIRIS_INTERNAL_IFACE
fi

# Firewall & DNS
iptables -F
iptables -t nat -A PREROUTING -i $AIRIS_INTERNAL_IFACE -p udp --dport 53 -j DNAT --to-destination 1.1.1.1
iptables -A FORWARD -i $AIRIS_INTERNAL_IFACE -o tun0 -j ACCEPT
iptables -t nat -A POSTROUTING -o tun0 -j MASQUERADE

# Shadowsocks
ss-local -s $AIRIS_SERVER_IP -p $AIRIS_PORT -l 1080 -k $AIRIS_PASSWORD -m $AIRIS_METHOD &
sleep 2
badvpn-tun2socks --tundev tun0 --netif-ipaddr 10.255.255.1 --netif-netmask 255.255.255.252 --socks-server-addr 127.0.0.1:1080 &
