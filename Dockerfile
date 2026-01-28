FROM alpine:latest
LABEL version="1.0"
LABEL project="Airis ShadowTunnel"

RUN apk add --no-cache shadowsocks-libev badvpn-tun2socks macchanger \
    iproute2 iptables bash nodejs npm python3 py3-pip sudo iw curl git fontconfig

# Auto-descarga de fuentes
RUN mkdir -p /app/fonts && \
    curl -L -o /app/fonts/Roboto-Bold.ttf https://github.com/google/fonts/raw/main/apache/roboto/Roboto-Bold.ttf && \
    curl -L -o /app/fonts/Roboto-Light.ttf https://github.com/google/fonts/raw/main/apache/roboto/Roboto-Light.ttf

WORKDIR /app
COPY . .
RUN cd server_ui && npm install
RUN pip3 install --no-cache-dir -r requirements.txt --break-system-packages
RUN chmod +x *.sh

ENTRYPOINT ["/bin/bash", "/app/entrypoint.sh"]
