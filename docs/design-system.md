# NETBOOST design system

## Identity

NETBOOST's mark is a custom, continuous-line **N**: two vertical network endpoints connected by a diagonal transfer path. Two small lime nodes distinguish the endpoints. It is geometric and intentionally avoids speedometer, lightning-bolt and stock-network clip-art clichés.

## Palette

| Token | Light | Dark | Use |
|---|---|---|---|
| Background | `#F3F7F8` | `#08171C` | App canvas |
| Surface | `#FFFFFF` | `#11262D` | Cards |
| Primary text | `#142B32` | `#EAF4F3` | Main text |
| Secondary text | `#61767D` | `#9BB0B3` | Labels |
| Accent | `#087E83` | `#2CD2C4` | Primary actions and active paths |
| Connected | `#229D6A` | `#B7ED78` | Connected status |
| Warning | `#C9892F` | `#F1B65D` | Warnings |

## UI rules

- Use one dominant connect/disconnect action on the home screen.
- Keep the path, rate and latency readouts legible; do not use decorative graphs that imply measured values when no tunnel is connected.
- Reserve lime for connected/active state. Teal is the general action and path accent.
- Cards use restrained contrast and consistent rounded corners; avoid gradients and excessive shadows.
- The Android foreground notification remains visible while the VPN tunnel is active, as required by Android foreground-service behavior.

## App package

- Display name: NETBOOST
- Android application ID: `com.netboost.mobile`
- Minimum Android version: 8.0 (API 26)
- Initial brand version: 0.1.0
- Native ABI: `arm64-v8a` for the current Android build
