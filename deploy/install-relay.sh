#!/usr/bin/env bash
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Run this installer as root: sudo bash install-relay.sh" >&2
  exit 1
fi

for tool in curl dpkg apt-get sha256sum; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Missing required command: $tool" >&2
    exit 1
  }
done

ARCH="$(dpkg --print-architecture)"
case "$ARCH" in
  amd64)
    CLIENT_SHA256="6a29c4bfcb603e6029185b13193dd908488adc5742fafec4473d6ab27699a045"
    SERVER_SHA256="565afd9e87d82ef149eb4f1637bed2043a9511f0ac0162d352d2bc838ae3bd8a"
    ;;
  arm64)
    CLIENT_SHA256="0f21fab74c0be560ca6d0abf5b72b8306981787d441703c54491b6da29592caf"
    SERVER_SHA256="b0d291c1f6b55e122da6cd776b3d3988c0f73eea479fde45889a14fde449a5ee"
    ;;
  *)
    echo "Unsupported VPS architecture: $ARCH (supported: amd64, arm64)." >&2
    exit 1
    ;;
esac

# This must match the exact mqvpn engine commit pinned in vendor/mqvpn.
# 0.25.0-beta1 is a pre-release; keep the app and relay on the same version.
VERSION="0.25.0"
RELEASE_TAG="v0.25.0-beta1"
BASE_URL="https://github.com/mqvpn/mqvpn/releases/download/$RELEASE_TAG"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "[1/5] Downloading mqvpn $RELEASE_TAG packages for $ARCH..."
curl -fsSL "$BASE_URL/mqvpn_${VERSION}_${ARCH}.deb" -o "$TMP_DIR/mqvpn.deb"
curl -fsSL "$BASE_URL/mqvpn-server_${VERSION}_${ARCH}.deb" -o "$TMP_DIR/mqvpn-server.deb"

echo "[2/5] Verifying upstream SHA-256 checksums..."
printf '%s  %s\n' "$CLIENT_SHA256" "$TMP_DIR/mqvpn.deb" | sha256sum -c -
printf '%s  %s\n' "$SERVER_SHA256" "$TMP_DIR/mqvpn-server.deb" | sha256sum -c -

echo "[3/5] Installing the matching client and relay packages..."
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y "$TMP_DIR/mqvpn.deb" "$TMP_DIR/mqvpn-server.deb"

echo "[4/5] Opening UDP 443 with UFW when available..."
if command -v ufw >/dev/null 2>&1; then
  ufw allow 443/udp || true
fi

echo "[5/5] Relay installed."
echo
echo "Check the service:"
echo "  systemctl status mqvpn-server"
echo
echo "Generate or display the private NETBOOST client link:"
echo "  sudo mqvpn-server-info"
echo
echo "IMPORTANT:"
echo "- Also allow inbound UDP 443 in your VPS provider firewall/security group."
echo "- Run mqvpn-server-info in a private terminal; its link contains an auth key."
echo "- Import that link into NETBOOST. Never publish it in source control or screenshots."
echo "- This client and relay use upstream pre-release v0.25.0-beta1; keep both on the same version."
