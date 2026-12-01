FROM alpine:3.21

LABEL org.opencontainers.image.title="PrivateByte Static IP Gateway Sidecar"
LABEL org.opencontainers.image.description="Lightweight WireGuard sidecar container for exposing Plex, Jellyfin, Home Assistant, and game servers behind Starlink & 5G CGNAT via a PrivateByte Static IP Gateway."
LABEL org.opencontainers.image.url="https://privatebyte.com/gateway"
LABEL org.opencontainers.image.source="https://github.com/privatebyte-com/gateway"
LABEL org.opencontainers.image.licenses="MIT"

RUN apk add --no-cache \
    wireguard-tools \
    iproute2 \
    iptables \
    ip6tables \
    ca-certificates \
    bash \
    curl

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wg show wg0 | grep -q "interface: wg0" || exit 1

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
