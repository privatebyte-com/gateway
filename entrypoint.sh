#!/usr/bin/env bash
set -euo pipefail

CONF_FILE="${WG_CONFIG_FILE:-/etc/wireguard/wg0.conf}"

if [ -n "${WG_CONF_BASE64:-}" ]; then
  mkdir -p "$(dirname "$CONF_FILE")"
  echo "$WG_CONF_BASE64" | base64 -d > "$CONF_FILE"
  chmod 600 "$CONF_FILE"
fi

if [ ! -f "$CONF_FILE" ]; then
  echo "[privatebyte-gateway] Missing WireGuard config at $CONF_FILE (or WG_CONF_BASE64 env var)." >&2
  echo "[privatebyte-gateway] Provision a $3/mo dedicated IPv4 tunnel at https://privatebyte.com/gateway" >&2
  exit 1
fi

chmod 600 "$CONF_FILE"
echo "[privatebyte-gateway] Bringing up WireGuard tunnel ($CONF_FILE)..."
wg-quick up "$CONF_FILE"

PUBLIC_IP=$(curl -fsS --max-time 6 https://privatebyte.com/ip || true)
if [ -n "$PUBLIC_IP" ]; then
  echo "[privatebyte-gateway] Tunnel active. Dedicated exit IPv4: $PUBLIC_IP"
fi

cleanup() {
  echo "[privatebyte-gateway] Shutting down WireGuard interface..."
  wg-quick down "$CONF_FILE" || true
  exit 0
}
trap cleanup SIGTERM SIGINT

while true; do
  sleep 30 &
  wait $!
done
