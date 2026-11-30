# Roblox Legacy for iOS 6

Experimental native client research for **iPhone 5 / iOS 6.1.4 / ARMv7**.

The goal is to connect to real Roblox services. This repository is a starting scaffold, not a functioning Roblox client or an installable IPA.

## Current status

- [x] Confirm target device and create repository
- [x] Add a minimal iOS 6 UIKit application shell
- [x] Add a small HTTP/JSON transport helper for public endpoints
- [ ] Verify current Roblox public API endpoints and response formats
- [ ] Implement game discovery and search
- [ ] Investigate supported account authentication
- [ ] Research the live game join handshake and networking
- [ ] Identify or develop a compatible 3D engine
- [ ] Produce and test a signed ARMv7 IPA on real hardware

## Hard constraints

The iPhone 5 is a 32-bit ARMv7 device. Current Roblox clients target much newer iOS releases and cannot simply be installed on iOS 6. Public web API access is separate from game-server joining. A working game join requires a compatible engine, asset pipeline, authentication/session flow, and real-time networking protocol.

iOS 6's TLS stack is obsolete and may not negotiate with current Roblox HTTPS endpoints. This project must test that limitation honestly. Do not work around it by disabling certificate validation. If a TLS compatibility service becomes necessary, it must not collect Roblox passwords or session cookies.

## Build notes

The source uses manual reference counting and APIs available in the iOS 6 era. Build with a toolchain that still has an iOS SDK and ARMv7 support. Recent Xcode releases may have removed the required 32-bit device support. A successful modern simulator build does not prove an iPhone 5 IPA works.

## Security

Never commit passwords, .ROBLOSECURITY cookies, join tickets, private tokens, or signing credentials. Use only your own account and respect Roblox's terms and security controls.

This is an independent, unofficial compatibility project and is not affiliated with Roblox.
