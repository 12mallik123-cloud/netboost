# NETBOOST Free Edition — Product Scope

## Objective

Create a no-subscription Android utility that works on the user's existing internet connection without a VPS, relay account, or VPN tunnel.

## Non-negotiable technical limits

- The free edition must not claim to aggregate Wi-Fi and cellular bandwidth.
- Android does not expose a general-purpose API that lets an ordinary app bond arbitrary internet connections into one faster connection without a remote endpoint.
- The app must not route traffic through an undisclosed proxy, VPN, relay, or third-party server.
- No speed percentage claims unless measured on real devices under controlled conditions.
- No background mobile-data use without clear user consent.

## Free edition feature set

1. Live connection status: Wi-Fi, cellular, Ethernet/other, and whether the device currently has validated internet connectivity.
2. Connection diagnostics: gateway/DNS reachability checks and a user-triggered latency/loss test to a clearly disclosed test endpoint.
3. Network handover observation: report when Android changes the default network; do not silently switch or tunnel traffic.
4. Data-use transparency: explain that diagnostics consume a small amount of data and show the amount when the platform exposes it.
5. Practical recommendations: explain weak signal, captive portal, DNS failure, and network handover conditions without promising to change carrier capacity.
6. Privacy-first operation: no account, no advertising SDK, no telemetry upload, and no persistent location permission.

## Explicitly out of scope

- Multipath bonding / packet striping across Wi-Fi and cellular.
- VPN tunnelling, relay server configuration, or proxying.
- Claims that DNS changes or a UI animation increase bandwidth.
- Unrequested background tests or mobile-data consumption.

## Acceptance criteria

- App opens and provides useful diagnostics with no server configuration.
- Core connection-status display works offline and updates when networks change.
- Tests cover network-state interpretation and diagnostic result formatting.
- Android build succeeds in CI and produces a debug APK.
- README clearly distinguishes diagnostics from actual bandwidth aggregation.
