# Roblox Legacy for iOS 6

Experimental native client research for **iPhone 5 / iOS 6.1.4 / ARMv7**.

The goal is to investigate whether a legacy-compatible client can reach Roblox services. This repository is not yet a functioning game client and does not currently produce an installable IPA.

## Rebuild direction

The active rebuild plan is documented in [docs/rebuild-architecture.md](docs/rebuild-architecture.md). The target remains ARMv7 / iOS 6.1.4. We are rebuilding the app shell and service compatibility layer cleanly; the historical IPA is a research reference, not code to redistribute. No working multiplayer client or installable IPA is claimed yet.

## ARMv7 build setup

The intended Theos build target and required legacy SDK/toolchain are documented in [build/README.md](build/README.md). Before publishing an IPA, run [the target verifier](tools/verify_ipa_target.py) to confirm ARMv7 and iOS deployment compatibility.

## Current source

- An iOS 6-style UIKit interface prototype with Games, Favorites, search filtering, and Diagnostics tabs. Games now has a **Load IDs** action for manually supplied universe IDs. This is a clean reconstruction of the legacy-era layout, not a pixel-perfect extraction of the proprietary original UI.
- A typed `RLExperience` model and `RLDiscoveryAdapter` that build metadata URLs for known universe IDs and parse the public games metadata response. The Games screen is wired to this known-ID lookup and displays returned metadata. See [docs/discovery-adapter.md](docs/discovery-adapter.md).
- An HTTPS JSON request helper with explicit connection ownership/cancellation, HTTP status handling, and a 2 MiB response cap. It retains normal TLS certificate validation and supports one request at a time.
- An IPA inspection script and a manual GitHub Actions workflow.

**Important:** this is a known-universe-ID metadata lookup, not Roblox's global Discover feed or global search. It does not implement authentication, joining, or gameplay. Live service compatibility and iOS 6 TLS negotiation are unverified.

## Inspect the two reference IPAs

Open **Actions → Inspect Roblox IPA releases → Run workflow**. When it finishes, open the roblox-ipa-analysis artifact and read ipa-analysis.md.

The workflow downloads these public release assets for analysis:

- ROBLOX_2.172.52864_ios_6.0.ipa — legacy baseline.
- com.roblox.robloxmobile-2.748.1526-Decrypted.ipa — modern comparison reference.

The workflow reports app metadata, executable CPU architecture, bundled frameworks, and URL host/path hints. It does not publish either app's executable, assets, or other proprietary contents.

## Engineering constraints

The iPhone 5 uses 32-bit ARMv7. A modern Roblox IPA cannot simply be installed on iOS 6, and copying modern API URLs into an old app does not create game compatibility. Public game discovery, metadata, authentication, joining, asset delivery, and real-time gameplay are separate engineering problems.

A real multiplayer client requires a compatible game engine and an understood, supported session/network protocol. The old iOS TLS stack may also be unable to negotiate with current HTTPS services. Do not disable certificate validation or collect passwords, .ROBLOSECURITY cookies, join tickets, or private tokens.

## Build status

The tabbed interface, known-ID metadata lookup flow, parser, and hardened single-request networking helper are implemented in source, but none has been compiled or device-tested. There is not yet an Xcode project or a verified ARMv7 build pipeline. A successful build must be tested on an actual iPhone 5 running iOS 6.1.4; a modern simulator build is not sufficient.

## Security and ownership

Do not commit IPA files, credentials, signing certificates, provisioning profiles, or private session data. Keep Roblox proprietary binaries and assets out of this source repository. This is an independent, unofficial research project and is not affiliated with Roblox.
