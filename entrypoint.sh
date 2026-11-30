#!/bin/sh
# Xray listens on 127.0.0.1:18080 (WS). Caddy listens on $PORT:
#   / and /healthz -> 200 "ok" (platform health checks)
#   $WS_PATH       -> reverse proxy to Xray (WebSocket upgrade passthrough)
#   anything else  -> 404
# Env vars (set in the platform dashboard, not baked into the image):
#   UUID     - VLESS client UUID (required)
#   WS_PATH  - WebSocket path, e.g. /x-abc123 (default /xray)
#   PORT     - public port the platform assigns (default 8080)
set -eu
PORT="${PORT:-8080}"
WS_PATH="${WS_PATH:-/xray}"
: "${UUID:?UUID env var is required}"
mkdir -p /etc/xray /etc/caddy
cat > /etc/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "port": 18080,
      "listen": "127.0.0.1",
      "protocol": "vless",
      "settings": {
        "decryption": "none",
        "clients": [ { "id": "${UUID}" } ]
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "${WS_PATH}" }
      }
    }
  ],
  "outbounds": [ { "protocol": "freedom" } ]
}
EOF
cat > /etc/caddy/Caddyfile <<EOF
:${PORT} {
  handle /healthz {
    respond "ok" 200
  }
  handle / {
    respond "ok" 200
  }
  handle ${WS_PATH} {
    reverse_proxy 127.0.0.1:18080
  }
  handle {
    respond "not found" 404
  }
}
EOF
/usr/local/bin/xray run -c /etc/xray/config.json &
exec /usr/local/bin/caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
