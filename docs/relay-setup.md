# Self-hosted NETBOOST relay

NETBOOST needs a reachable relay. The server is not embedded in the APK and no shared public relay is operated by this repository.

## Supported deployment

The current NETBOOST Android engine is pinned to upstream `v0.25.0-beta1`. The installer uses the matching relay release and verifies SHA-256 checksums. This is a pre-release pairing; do not silently upgrade only one side to a different protocol version.

Use a Debian 12 or Ubuntu 22.04+ VPS with a public address, amd64 or arm64 architecture, root access and inbound UDP/443. The upstream server package configures the tunnel interface, forwarding and NAT.

Run the installer:

```bash
curl -fsSL https://raw.githubusercontent.com/12mallik123-cloud/netboost/main/deploy/install-relay.sh | sudo bash
```

The script downloads the pinned upstream `v0.25.0-beta1` `mqvpn` and `mqvpn-server` packages for the VPS architecture, verifies both SHA-256 checksums, installs them and allows UDP/443 through UFW when UFW is present.

## Generate a client profile

On the VPS:

```bash
sudo mqvpn-server-info
```

The command prints a connection URI and QR code. The URI includes a pre-shared authentication key and server certificate pin. Treat it as a secret. Do not paste it into public issues, repository files, or public messaging channels.

Import the URI on the Android device by pasting it into NETBOOST's server setup, or opening its QR/deep link. The protocol URI scheme remains `mqvpn://` for compatibility with the server.

## Firewall

Allow inbound:

- UDP 443 to the VPS.
- TCP 22 only from trusted administrator addresses (or your chosen SSH management port).

Allow UDP 443 in the hosting provider's firewall/security-group settings as well as the host firewall. The installer does not override the provider firewall.

## Verify

```bash
sudo systemctl status mqvpn-server
sudo mqvpn-server-info
```

Test both paths from the phone. The cellular network may be behind carrier-grade NAT; outbound UDP is normally viable, but provider/carrier filtering can still block the tunnel.

## Operations

- Keep Debian/Ubuntu and the upstream packages updated.
- Protect the server authentication link.
- Rotate a client's key if the URI is exposed.
- Do not expose an optional control API on a public interface.
- Monitor VPS bandwidth and monthly transfer limits: all tunneled traffic exits through this VPS.
