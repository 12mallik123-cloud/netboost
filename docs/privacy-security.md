# Privacy and security

## Traffic flow

When NETBOOST is connected, device traffic selected by the VPN route is tunneled to the server configured by the user. The relay then forwards it to the public internet. The VPS provider and the relay administrator are therefore within the user's trust boundary.

## Credentials

The server connection URI contains a pre-shared authentication key and a server certificate pin. Anyone who obtains the URI can attempt to use that credential. Do not publish it in screenshots, source control, issue reports or public chat. If it leaks, rotate the user credential on the server and import a replacement link.

NETBOOST does not store a server credential in this repository. The relay installer only installs upstream packages; the user generates and controls the server link.

## Telemetry

The upstream mqvpn README states that its apps contain no analytics or telemetry. NETBOOST-specific code in this repository does not add analytics SDKs or telemetry endpoints.

## Android permissions and system behavior

- Android's standard VPN consent is required before starting the tunnel.
- The app uses network access and network-state permissions needed by the VPN implementation.
- A foreground-service notification is shown while the tunnel is active.
- VPN traffic may include DNS and application traffic; disconnect the VPN to return to the normal network route.

## Operational cautions

- Use a VPS you trust and keep its operating system and packages updated.
- Permit only the required inbound UDP port (443 by default) and SSH management access.
- Do not expose the server control API to the public internet.
- Protect the authentication link like a password.
- Review your mobile-data allowance before enabling the cellular path.
- A VPN tunnel is not a guarantee of anonymity, censorship bypass, or increased throughput in every network condition.
