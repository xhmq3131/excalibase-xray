# excalibase-xray
Xray (VLESS + WebSocket) container image for Excalibase Cloud free beta.
- Dockerfile — Alpine + Xray-core v26.11.9 (downloaded at build time from the official XTLS release)
- entrypoint.sh — generates the Xray config from env vars at container start
- .github/workflows/build.yml — builds and pushes ghcr.io/xhmq3131/excalibase-xray:latest on every push to main
No credentials in this repo. The container takes UUID, WS_PATH and PORT from environment variables set in Excalibase Studio.
