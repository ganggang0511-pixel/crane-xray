#!/bin/sh
# Generate Xray config from environment and run VLESS+WS inbound.
# Required: UUID. Optional: PORT (default 8080), WSPATH (default /tk-rail).
set -eu

if [ -z "${UUID:-}" ]; then
  echo "ERROR: UUID environment variable is not set" >&2
  exit 1
fi

# Basic UUID format check (8-4-4-4-12 hex).
case "$UUID" in
  ????????-????-????-????-????????????) ;;
  *)
    echo "ERROR: UUID is not in UUID format" >&2
    exit 1
    ;;
esac
case "$UUID" in
  *[!0-9a-fA-F-]*)
    echo "ERROR: UUID contains non-hex characters" >&2
    exit 1
    ;;
esac

PORT="${PORT:-8080}"
WSPATH="${WSPATH:-/tk-rail}"
case "$WSPATH" in
  /*) ;;
  *)
    echo "ERROR: WSPATH must start with /" >&2
    exit 1
    ;;
esac

CONFIG_PATH="${CONFIG_PATH:-/tmp/xray-config.json}"
XRAY_BIN="${XRAY_BIN:-/usr/local/bin/xray}"

cat > "$CONFIG_PATH" <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "tag": "vless-ws-in",
      "listen": "0.0.0.0",
      "port": $PORT,
      "protocol": "vless",
      "settings": {
        "clients": [ { "id": "$UUID" } ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "$WSPATH" }
      },
      "sniffing": { "enabled": true, "destOverride": ["http", "tls"] }
    }
  ],
  "outbounds": [
    { "tag": "direct", "protocol": "freedom" },
    { "tag": "block", "protocol": "blackhole" }
  ]
}
EOF

echo "Starting Xray VLESS+WS on port $PORT path $WSPATH"
exec "$XRAY_BIN" run -config "$CONFIG_PATH"
