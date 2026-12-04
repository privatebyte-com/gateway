# PrivateByte Static IP Gateway Docker Sidecar

[![Gateway Status](https://privatebyte.com/tools/badge/gateway.svg)](https://privatebyte.com/gateway)
[![CGNAT Checker](https://privatebyte.com/tools/badge/cgnat-checker.svg)](https://privatebyte.com/tools/cgnat-checker)

Lightweight multi-arch (`linux/amd64`, `linux/arm64`) WireGuard sidecar container that exposes **Plex, Jellyfin, Home Assistant, Minecraft, Valheim, or reverse proxies** behind **Starlink, T-Mobile 5G Home Internet, JioFiber, Vodafone DS-Lite, or Fiber CGNAT** without touching host routing tables.

- **Dedicated Public IPv4 Tunnel:** [PrivateByte Static IP Gateway ($3/mo)](https://privatebyte.com/gateway) (Dallas, London, Amsterdam + APAC Static ISP options in [SG, JP, KR, TW, TH](https://privatebyte.com/static-ip/asia-gateway))
- **Raw TCP + UDP Support:** Unlike HTTP-only reverse tunnels, game servers (`UDP 2456`, `UDP 8211`, `TCP 25565`) and Plex (`TCP 32400`) receive direct inbound packets with PersistentKeepalive (`25s`).
- **Diagnostic Tools:**
  - [Am I Behind CGNAT? (5-Second Checker)](https://privatebyte.com/tools/cgnat-checker)
  - [Global ISP CGNAT Dataset (185 Carriers)](https://privatebyte.com/research/isp-cgnat-index)
  - [CGNAT & Static IP Technical Q&A Glossary](https://privatebyte.com/glossary/cgnat-static-ip)
  - [Tunnel Alternatives: Cloudflare Tunnel, ngrok & Tailscale Funnel](https://privatebyte.com/compare)
  - [Open 3-POP Network & Throughput Benchmarks](https://privatebyte.com/benchmarks)
  - [Client-Side WireGuard `wg0.conf` Generator](https://privatebyte.com/tools/wireguard-config-generator)
  - [Open TCP Port Checker (150 Ports)](https://privatebyte.com/tools/port-checker)

---

## Quickstart (`docker-compose.yml`)

1. Download your `wg0.conf` from your [PrivateByte Gateway dashboard](https://privatebyte.com/gateway) (or pass `WG_CONF_BASE64` as an environment secret).
2. Attach any container to the sidecar's network stack with `network_mode: "service:gateway"`:

```yaml
services:
  gateway:
    image: ghcr.io/privatebyte-com/gateway:latest
    cap_add:
      - NET_ADMIN
    devices:
      - /dev/net/tun:/dev/net/tun
    sysctls:
      - net.ipv4.conf.all.src_valid_mark=1
    volumes:
      - ./wg0.conf:/etc/wireguard/wg0.conf:ro
    restart: unless-stopped

  plex:
    image: lscr.io/linuxserver/plex:latest
    network_mode: "service:gateway"
    depends_on:
      - gateway
    volumes:
      - ./plex-config:/config
      - ./media:/media:ro
    restart: unless-stopped
```

3. Verify your inbound port from three external datacenters (Dallas, London, Amsterdam) at [`privatebyte.com/tools/port-checker/32400`](https://privatebyte.com/tools/port-checker/32400).

## Included Examples

- [`examples/plex-cgnat.yml`](./examples/plex-cgnat.yml): Direct-play Plex Media Server (`TCP 32400`) behind Starlink or 5G CGNAT
- [`examples/minecraft-cgnat.yml`](./examples/minecraft-cgnat.yml): Self-hosted Minecraft Java (`TCP 25565`) behind apartment/fiber CGNAT

## License

MIT. Built by [PrivateByte](https://privatebyte.com).
