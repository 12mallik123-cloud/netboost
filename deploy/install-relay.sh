#!/usr/bin/env bash
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Run this installer as root: curl .../install-relay.sh | sudo bash" >&2
  exit 1
fi

for tool in curl dpkg apt-get; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Missing required command: $tool" >&2
    exit 1
  }
done

ARCH="$(dpkg --print-architecture)"
case "$ARCH" in
  amd64|arm64) ;;
  *)
    echo "Unsupported VPS architecture: $ARCH (supported: amd64, arm64)." >&2
    exit 1
    ;;
esac

echo "[1/4] Reading the latest upstream mqvpn release..."
RELEASE_JSON="$(curl -fsSL https://api.github.com/repos/mqvpn/mqvpn/releases/latest)"
VERSION="$(printf '%s' "$RELEASE_JSON" | sed -nE 's/.*"tag_name":[[:space:]]*"v([^"]+)".*/\1/p' | head -n1)"
if [[ -z "$VERSION" ]]; then
  echo "Could not determine the latest upstream release version." >&2
  exit 1
fi

BASE_URL="https://github.com/mqvpn/mqvpn/releases/download/v$VERSION"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "[2/4] Downloading mqvpn $VERSION packages for $ARCH..."
curl -fsSL "$BASE_URL/mqvpn_${VERSION}_${ARCH}.deb" -o "$TMP_DIR/mqvpn.deb"
curl -fsSL "$BASE_URL/mqvpn-server_${VERSION}_${ARCH}.deb" -o "$TMP_DIR/mqvpn-server.deb"

echo "[3/4] Installing the server..."
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y "$TMP_DIR/mqvpn.deb" "$TMP_DIR/mqvpn-server.deb"

if command -v ufw >/dev/null 2>&1; then
  ufw allow 443/udp || true
fi

echo "[4/4] Relay installed."
echo
echo "Check the service:"
echo "  systemctl status mqvpn-server"
echo
echo "Generate or display the private NETBOOST client link:"
echo "  mqvpn-server-info"
echo
echo "IMPORTANT:"
echo "- Also allow inbound UDP 443 in your VPS provider firewall/security group."
echo "- Run mqvpn-server-info in a private terminal; its link contains an auth key."
echo "- Import that link into NETBOOST. Never publish it in source control or screenshots."
