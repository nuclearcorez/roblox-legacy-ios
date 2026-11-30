# Building the Cydia .deb

The package builder accepts a **compiled** `RobloxLegacy.app` bundle. It does not compile Objective-C source or turn an IPA into a working app.

From the repository root, after a successful ARMv7/iOS 6 build:

```sh
bash cydia/package-deb.sh /path/to/RobloxLegacy.app
```

Or specify the output path:

```sh
bash cydia/package-deb.sh /path/to/RobloxLegacy.app ./RobloxLegacy_0.1.0_iphoneos-arm.deb
```

The script:
- Installs the app bundle under `/Applications/RobloxLegacy.app`.
- Sets the Debian package architecture to `iphoneos-arm` (32-bit).
- Checks the bundle identifier, executable, minimum iOS version, and ARMv7 Mach-O slice before packaging.
- Uses `dpkg-deb` to create the package.

**Current status:** this repository does not yet contain a compiled, verified app bundle, so no installable `.deb` has been produced. The package is only a UI/metadata prototype at this stage; even after packaging, it will not provide Roblox gameplay until a compatible engine and service/session implementation exist.

Do not package Roblox's proprietary executable, assets, or other redistributed content.
