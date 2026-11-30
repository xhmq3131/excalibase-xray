#!/bin/sh
# Generates /etc/xray/config.json from env vars, then runs xray.
# Env vars (set in Excalibase Studio, not baked into the image):
#   UUID     - VLESS client UUID (required)
#   WS_PATH  - WebSocket path, e.g. /x-abc123 (default /xray)
#   PORT     - port the platform assigns (default 8080)
set -eu
PORT="${PORT:-8080}"
WS_PATH="${WS_PATH:-/xray}"
: "${UUID:?UUID env var is required}"
mkdir -p /etc/xray
cat > /etc/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "port": ${PORT},
      "listen": "0.0.0.0",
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
exec /usr/local/bin/xray run -c /etc/xray/config.json
