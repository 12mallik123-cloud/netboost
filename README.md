# NETBOOST

**Free edition development branch — no VPS required.**

This branch is the development track for a no-server Android network diagnostics utility. It is intended to work on the user's existing Wi-Fi or mobile-data connection without a paid relay, VPS, VPN tunnel, or account.

**Important:** this branch is not yet a completed free APK. The existing `main` branch remains the relay-dependent multipath client described below. The no-server edition is being developed under [the free-edition scope](docs/free-edition-scope.md).

## What the free edition is intended to do

- Show the active Android network type and internet validation state.
- Observe network changes and handovers.
- Run user-triggered connection diagnostics, with the test endpoint disclosed.
- Explain common connectivity problems and show measured results.
- Work without a server setup, VPN permission, or monthly subscription.

## What it cannot do

It cannot combine Wi-Fi and cellular bandwidth into one bonded connection without a remote endpoint that receives and reassembles traffic. Android does not provide an ordinary app with a way to achieve that globally without infrastructure. This branch will not pretend that DNS changes, animations, or a local-only feature can increase the bandwidth supplied by the carrier.

## Current status

- [x] Created the `free-no-server` development branch.
- [x] Defined the no-server feature scope and technical acceptance criteria.
- [ ] Implement the no-server Android UI and network monitoring.
- [ ] Add automated tests.
- [ ] Build and verify a free-edition APK in CI.
- [ ] Test on a physical Android phone.

## Existing relay-based edition

The `main` branch is the original multipath client built on [mqvpn](https://github.com/mqvpn/mqvpn). It requires a user-operated relay VPS and is not the free no-server edition. See the main branch README for its build and relay instructions.

## Privacy and safety principles

- No hidden proxy or relay.
- No background diagnostics without user action.
- No unsubstantiated speed claims.
- No upload of diagnostic results by default.
