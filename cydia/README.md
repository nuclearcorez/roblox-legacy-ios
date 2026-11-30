# Roblox Legacy Cydia repository

This directory is the source for the project's APT/Cydia repository.

## Repository URL

After GitHub Pages is enabled and the publishing workflow succeeds, add this source in Cydia:

`https://nuclearcorez.github.io/repo/`

## Status

The APT repository publisher is being set up, but there is **no installable Roblox Legacy .deb package yet**. A packaging script is now available at [package-deb.sh](package-deb.sh); it validates a compiled ARMv7 app bundle before creating a Debian package. The app source is still research-stage and does not produce a verified iOS 6 app. The repository index must remain empty until a legitimate, independently built package is added.

Do not put Roblox's proprietary IPA, executable, assets, credentials, session cookies, or signing certificates in this repository.

## Add a package later

1. Build and verify an independently authored ARMv7 app bundle for the target device. See [build/README.md](../build/README.md).
2. Run [package-deb.sh](package-deb.sh) to create the .deb. See [PACKAGING.md](PACKAGING.md).
3. Confirm its control metadata uses `Architecture: iphoneos-arm` for the 32-bit iOS 6 target.
4. Publish the finished `.deb` into the separate Pages repository at `repo/debs/` (or the configured repository host), then regenerate `Packages` and `Packages.gz`.

## Enable GitHub Pages

In the GitHub repository, open **Settings → Pages** and set **Build and deployment → Source** to **GitHub Actions**. Then run the **Publish Cydia Repository** workflow from the Actions tab.

This project is unofficial and is not affiliated with Roblox.
