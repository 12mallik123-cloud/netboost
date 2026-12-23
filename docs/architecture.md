# NETBOOST architecture

## Product architecture

NETBOOST is a branded Android distribution built on the pinned mqvpn multipath implementation. The project avoids writing a second VPN protocol stack.

```
Android apps
    |
Android VPN permission + VpnService
    |
TUN interface
    |
NETBOOST Android UI / mqvpn Android SDK
    |
libmqvpn (native C/JNI)
    |
MASQUE CONNECT-IP over Multipath QUIC
    |                        |
UDP socket on Wi-Fi         UDP socket on cellular
    |                        |
    +----------- public network -----------+
                         |
                User-operated relay VPS
                         |
                  Public Internet
```

## Components

- `android/app`: Jetpack Compose application, connection flow, settings, statistics and path display.
- `android/sdk-core`: VPN service and client lifecycle.
- `android/sdk-network`: network discovery and path binding.
- `android/sdk-runtime`: native engine polling/runtime integration.
- `android/sdk-native`: JNI bridge and native library integration.
- `libmqvpn`: multipath transport and tunnel engine.
- Relay server: terminates the MASQUE tunnel, forwards routed IP traffic and performs NAT.

The upstream implementation uses a C networking engine and XQUIC. The exact dependency pins and upstream license notices are retained in the `vendor/mqvpn` submodule.

## Connection lifecycle

1. The user imports a server link generated on their relay.
2. NETBOOST validates and stores the server address, authentication key and pinned server certificate.
3. The user taps Connect. Android displays its standard VPN-consent screen when permission has not yet been granted.
4. The foreground VPN service creates the TUN interface and starts the native multipath engine.
5. The network monitor detects available transports and binds separate UDP paths to available networks.
6. The scheduler uses the configured mode and current path conditions to distribute packets, maintain connectivity or fail over.
7. Android shows the foreground-service notification while the VPN is active.

## Constraints

- Android/OEM network availability, background execution policy, SIM data policy and carrier behavior affect which paths can be active.
- A single physical internet connection cannot be split into extra independent capacity by this app.
- One active Android VPN service usually excludes another VPN at the same time.
- The relay's location, CPU, transit provider, UDP reachability and egress capacity can limit results.
- The Android UI currently follows the upstream app flow. NETBOOST brand changes are applied reproducibly by `scripts/rebrand_android.py` during the build; the native transport is not modified.

## Pinned upstream

- Repository: https://github.com/mqvpn/mqvpn
- Commit: `3bc608d483f6ab41714c0c9f1b459f7b1ad4cf9b`
- Upstream release represented by that commit: 0.25.0
- License: Apache-2.0 (see `vendor/mqvpn/LICENSE` and `vendor/mqvpn/NOTICE`).
