# ARMv7 / iOS 6 build setup

The application sources are Objective-C using UIKit/Foundation and manual reference counting. `build/Makefile` defines the intended Theos target: iOS 6.1 SDK, ARMv7 only.

## Required local toolchain

- Theos installed and configured.
- An iPhoneOS 6.1 SDK available under the Theos SDK directory (the SDK is not vendored here).
- A compatible compiler/linker toolchain that still emits 32-bit ARM iOS binaries.

From the repository root, run:

```sh
cd build
make package
```

The exact SDK/compiler combination matters. Current Xcode releases no longer provide a supported ARMv7 iOS application toolchain, so a successful modern Xcode build must not be assumed. This repository intentionally does not download or redistribute Apple's SDK.

## Verify an IPA

After producing an IPA, run:

```sh
python3 tools/verify_ipa_target.py path/to/RobloxLegacy.ipa
```

The verifier checks that the app executable contains an ARMv7 Mach-O slice and that its encoded minimum iOS version is no newer than 6.1.4. It does not prove the app launches or that Roblox services/gameplay work. Install testing on a physical iPhone 5 running iOS 6.1.4 remains required.

## Current limitation

A reproducible hosted GitHub Actions build has not been established yet because the required iOS 6 SDK/toolchain is not present in the repository and should not be redistributed. The Theos Makefile is a target configuration, not evidence of a completed build. Do not publish an IPA until the verifier and device test pass.
