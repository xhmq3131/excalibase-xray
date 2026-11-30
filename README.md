# excalibase-xray
Xray (VLESS + WebSocket) container image for free PaaS hosting (first Excalibase, now Royat).
- Dockerfile — Alpine + Xray-core v26.11.9 + Caddy v2.10.2 (both downloaded at build time from official releases)
- entrypoint.sh — Xray listens on 127.0.0.1:18080 (WS); Caddy listens on $PORT, answers / and /healthz with 200 (platform health checks) and reverse-proxies the WS path to Xray
- .github/workflows/build.yml — builds and pushes ghcr.io/xhmq3131/excalibase-xray:latest on every push to main
No credentials in this repo. The container takes UUID, WS_PATH and PORT from environment variables set in the platform dashboard.
