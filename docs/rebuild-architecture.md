# Rebuild plan: Roblox Legacy for iPhone 5

## Target

- Device: iPhone 5
- OS: iOS 6.1.4
- CPU: ARMv7 (32-bit)
- App target: native iOS application, minimum iOS 6.0
- Distribution target: IPA for testing; optional Cydia package for the original app wrapper only

## Chosen engineering direction

Build a clean-room, 32-bit client shell and compatibility layer around documented/public service behavior. Treat the historical iOS 6 IPA as a research reference for protocol and engine architecture, not as source code to copy into this public repository. The modern ARM64 IPA is a behavior/reference source only; its executable code cannot run on ARMv7.

The old client binary appears to contain a native Roblox engine, but this repository does not contain a redistributable copy of that engine. The project must not claim to be a working game client until an authorized engine is available and successfully launches a real session.

## Architecture

1. **iOS 6 application layer**
   - UIKit code compatible with the iOS 6 SDK and manual reference counting.
   - Home, game/place details, connection state, and diagnostics screens.
   - No credential collection in the prototype UI.

2. **Service compatibility layer**
   - HTTPS only, normal certificate validation.
   - Public, unauthenticated discovery and metadata calls first.
   - Explicit request/response models and endpoint tests.
   - Authentication is out of scope until an official, safe, supported flow is identified. Never ask users to paste passwords, .ROBLOSECURITY cookies, join tickets, or private tokens into this app.

3. **Legacy engine boundary**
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
- [ ] Identify currently supported, unauthenticated endpoints from official documentation or observed public behavior.
- [ ] Implement only verified request/response formats.
- [ ] Add fixture-based tests for parsing and error handling.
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

This repository currently contains a small Objective-C UIKit shell, a generic HTTPS JSON helper, IPA inspection tooling, and static-analysis notes. It does not yet contain a full Roblox client, a compatible game engine source tree, a verified iOS 6 build pipeline, or a working login/join implementation.

A modern ARM64 executable cannot be converted into ARMv7 by deleting files. The practical route is to preserve the ARMv7 target, implement a clean compatibility layer, and separately solve the engine and server-protocol compatibility problems.
