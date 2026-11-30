# Rebuild plan: Roblox Legacy for iPhone 5

## Target

- Device: iPhone 5
- OS: iOS 6.1.4
- CPU: ARMv7 (32-bit)
- App target: native iOS application, minimum iOS 6.0
- Distribution target: IPA for testing; optional Cydia package for the original app wrapper only

## Chosen engineering direction

**Hybrid target: retain the legacy iOS 6 interface and ARMv7 client foundation, while adapting verified modern Roblox service/API behavior behind a new compatibility layer.** The old UI is the presentation baseline; modern service behavior is the protocol reference. Do not transplant the modern ARM64 executable, frameworks, or compiled backend into the old app: ARM64 code cannot execute on the iPhone 5's ARMv7 CPU, and modern APIs may require newer TLS, authentication, or platform capabilities.

Build a clean-room compatibility layer that translates between the legacy app's expected data and currently verified service responses. Treat both historical and modern IPAs as research references, not source code to copy into this public repository. Reuse only original project code and documented/public behavior; do not redistribute Roblox proprietary binaries or assets.

The old client binary appears to contain a native Roblox engine, but this repository does not contain a redistributable copy of that engine. The project must not claim to be a working game client until an authorized engine is available and successfully launches a real session.

## Architecture

1. **Legacy iOS 6 presentation layer**
   - Recreate/retain the old client's visual layout, navigation, menus, and iPhone-sized interaction patterns using iOS 6-compatible UIKit.
   - Keep UI code separate from networking and game-session logic.
   - No credential collection in prototype screens.

2. **Modern-service compatibility layer**
   - Study modern-client behavior and official/public documentation to identify current service contracts.
   - Implement verified metadata and other permitted service calls with explicit request/response models and fixture tests.
   - Keep global Discover/search separate from metadata lookup: the current adapter only fetches details for already-known universe IDs; it does not claim to implement the Discover feed.
   - Translate modern responses into the legacy UI's data model; isolate version-specific endpoint logic behind adapters.
   - HTTPS only with normal certificate validation. Do not assume modern endpoints work on iOS 6; test TLS and server requirements on-device.
   - Authentication and session creation require an official, safe, supported flow. Never ask users to paste passwords, .ROBLOSECURITY cookies, join tickets, or private tokens into the app.

3. **Legacy ARMv7 game-engine boundary**
   - Define a narrow interface for launching a place with a validated join configuration.
   - Do not mix API code with engine internals.
   - Do not copy proprietary Roblox executable code, frameworks, or assets into this repository or its public Cydia package.
   - Any engine integration must be authorized and separately validated for ARMv7/iOS 6.

4. **Build and packaging**
   - Establish a reproducible ARMv7/iOS 6 build toolchain before claiming an IPA build.
   - Verify the executable architecture and minimum OS in CI.
   - Produce a Cydia .deb only for original project files; it must not bundle Roblox proprietary components.

## Milestones and acceptance criteria

### M0 — Source and toolchain baseline
- [x] Confirm target device/OS/architecture.
- [x] Inspect legacy IPA metadata and record static join/login clues.
- [ ] Add a reproducible iOS 6/ARMv7 build configuration.
- [ ] CI proves the output is Mach-O armv7 and has minimum OS <= 6.1.4.

### M1 — Rebuilt app shell
- [ ] Replace the placeholder screen with a usable iPhone 5-sized home/diagnostics UI.
- [ ] Add safe networking status and clear error messages.
- [ ] Install and launch on a physical iPhone 5 running iOS 6.1.4.

### M2 — Public service compatibility
- [x] Add an `RLExperience` model and URL/response adapter for public metadata lookup by known universe IDs.
- [ ] Compare modern-client behavior with official documentation and identify currently supported service contracts.
- [ ] Implement only verified request/response formats behind versioned adapters.
- [ ] Translate verified service data into the legacy UI's models.
- [ ] Add fixture-based tests for parsing, errors, and compatibility mapping.
- [ ] Confirm TLS works on the target OS without disabling certificate validation.

### M3 — Session and game transport research
- [ ] Determine whether an authorized legacy engine can be used.
- [ ] Establish a supported authentication/session flow without exposing credentials.
- [ ] Determine whether current game join and real-time transport protocols are compatible.
- [ ] Do not advertise multiplayer support until an actual session succeeds.

### M4 — Release
- [ ] Build and install-test an IPA on the target device.
- [ ] Publish a Cydia package containing only original project components.
- [ ] Document limitations and exact tested server behavior.

## Current truth

This repository currently contains a small Objective-C UIKit shell, a generic HTTPS JSON helper, an `RLExperience` metadata model and parser for known universe IDs, IPA inspection tooling, and static-analysis notes. The metadata adapter is not a global Discover feed and is not yet wired into the UI or live-tested. The repository does not yet contain a full Roblox client, a compatible game engine source tree, a verified iOS 6 build pipeline, or a working login/join implementation.

A modern ARM64 executable cannot be converted into ARMv7 by deleting files. The practical route is to preserve the ARMv7 target, implement a clean compatibility layer, and separately solve the engine and server-protocol compatibility problems.
