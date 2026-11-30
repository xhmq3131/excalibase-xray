# Xray VLESS+WS container for PaaS (Royat etc.)
# Caddy fronts Xray: answers / and /healthz with 200, reverse-proxies the WS path to Xray.
# No credentials baked in: UUID / WS path / PORT come from env vars set in the platform dashboard.
FROM alpine:3.20
RUN apk add --no-cache ca-certificates curl unzip tar \
 && curl -fsSL -o /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/download/v26.11.9/Xray-linux-64.zip \
 && unzip -q /tmp/xray.zip -d /tmp/xray \
 && mv /tmp/xray/xray /usr/local/bin/xray \
 && curl -fsSL -o /tmp/caddy.tar.gz https://github.com/caddyserver/caddy/releases/download/v2.10.2/caddy_2.10.2_linux_amd64.tar.gz \
 && tar -xzf /tmp/caddy.tar.gz -C /tmp \
 && mv /tmp/caddy /usr/local/bin/caddy \
 && chmod +x /usr/local/bin/xray /usr/local/bin/caddy \
 && rm -rf /tmp/xray /tmp/xray.zip /tmp/caddy.tar.gz
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
