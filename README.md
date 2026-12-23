# NETBOOST

**One stronger connection.**

NETBOOST is an Android multi-link internet client. When two or more independent connections are available at the same time (for example Wi-Fi and mobile data), it can carry traffic over multiple paths and combine their capacity through a relay server that you control.

This repository deliberately reuses the existing [mqvpn](https://github.com/mqvpn/mqvpn) multipath engine instead of attempting to recreate a QUIC/MASQUE transport stack. The upstream engine is pinned as a Git submodule at commit `3bc608d483f6ab41714c0c9f1b459f7b1ad4cf9b` and is licensed under Apache-2.0. NETBOOST uses its own application ID, name, icon and visual theme. It does **not** use the upstream mqvpn name or logo as its product identity.

## What it does

- Routes device traffic through Android's VPN service after the user grants Android's VPN permission.
- Supports concurrent network paths, including Wi-Fi and cellular, subject to device, carrier and network availability.
- Uses Multipath QUIC and MASQUE CONNECT-IP in the upstream engine.
- Provides a one-tap connect/disconnect control after the relay is configured.
- Shows path, throughput and connection statistics using the upstream Android application.
- Runs as an Android foreground VPN service with an OS notification while connected.

## Important limitations

- **A relay server is required.** NETBOOST does not ship with a public relay or free VPN account. Deploy the relay on an Ubuntu 22.04+/Debian 12+ VPS, then import its `mqvpn://` connection link into NETBOOST.
- Combining two links can increase throughput only when both links are simultaneously usable and the server/network conditions support it. NETBOOST cannot create bandwidth or promise a fixed percentage increase.
- Mobile data may be consumed while Wi-Fi is active. Check the selected paths and your carrier plan before connecting.
- A relay adds routing distance and can increase latency. A poor relay or weak second link can make performance worse.
- Android permits only one active VPN service at a time on most devices. Disconnect another VPN before using NETBOOST.
- Current upstream Android native builds target `arm64-v8a` and Android 8.0/API 26 or later.

## Repository layout

```
brand/                  NETBOOST vector logo and Android launcher assets
deploy/                 Self-hosted relay installation helper
docs/                   Architecture, design and privacy notes
scripts/                Rebranding and local Android build scripts
vendor/mqvpn/            Pinned upstream multipath engine (Git submodule)
.github/workflows/       Android CI build and test workflow
```

## Build the Android app

Requirements: Linux, Git with submodule support, JDK 21, Android SDK command-line tools, Android NDK `30.0.16248370`, CMake `3.22.1`, and the Android platform/build tools required by the upstream Gradle project.

Clone the repository including the pinned engine:

```bash
git clone --recurse-submodules https://github.com/12mallik123-cloud/netboost.git
cd netboost
```

Build a debug APK:

```bash
scripts/build_netboost_android.sh
```

The output is:

```
vendor/mqvpn/android/app/build/outputs/apk/debug/app-debug.apk
```

The build also stages the upstream Apache-2.0 notice and the XQUIC, BoringSSL and lwIP license texts into the APK. Every push to `main` and every pull request runs the Android unit tests and builds a debug APK. GitHub Actions uploads the APK as an artifact named `netboost-android-debug`. The debug APK is signed with the runner's debug key for testing. A production release needs a private, persistent signing key; do not commit that key to this repository.

## Set up the relay

Use a Debian 12 or Ubuntu 22.04+ VPS with a public IPv4 address and permission to receive UDP traffic on port 443. Run:

```bash
curl -fsSL https://raw.githubusercontent.com/12mallik123-cloud/netboost/main/deploy/install-relay.sh | sudo bash
```

Then run `sudo mqvpn-server-info` on the VPS. It prints a connection link and QR code. Treat that link as a password: it contains the client authentication key and server certificate pin. In NETBOOST, paste the link or open the QR code link on the Android device. Make sure UDP/443 is allowed by both the VPS firewall and the hosting provider's network firewall.

The installer downloads the pinned upstream mqvpn and mqvpn-server Debian packages for `v0.25.0-beta1` and verifies their SHA-256 hashes before installation. This is the same pre-release engine version embedded in the Android client; keep the client and relay on the matching version. It does not send server credentials to NETBOOST or this repository.

## Design identity

NETBOOST uses a custom geometric network-path monogram, dark ink/navy surfaces, restrained teal accents and a lime connection indicator. See [the design system](docs/design-system.md) and [the vector source](brand/netboost-mark.svg).

## Security and privacy

The Android client is based on upstream mqvpn code. The upstream project documents that its apps contain no analytics or telemetry. All tunneled traffic is sent to the relay you configure; the relay operator (you or whoever controls that VPS) is part of your trust boundary. See [Privacy and security](docs/privacy-security.md).

## Upstream and license

- Engine and Android implementation: [mqvpn/mqvpn](https://github.com/mqvpn/mqvpn), pinned to `3bc608d483f6ab41714c0c9f1b459f7b1ad4cf9b` (`v0.25.0-beta1`, an upstream pre-release). The self-hosted relay installer pins the matching server packages.
- Upstream license: Apache License 2.0. Its license and notices are embedded into the Android APK by the upstream staging script; third-party licenses for XQUIC, BoringSSL and lwIP are embedded alongside them.
- `LICENSE-NETBOOST` applies only to NETBOOST-authored scripts, documentation and brand assets in this repository. The upstream submodule and its dependencies retain their own licenses and notices.
- The upstream mqvpn name and logo are excluded from its Apache license. NETBOOST therefore uses a separate app name, application ID and icon.

NETBOOST is an independent downstream build and is not endorsed by or affiliated with the mqvpn maintainers.
