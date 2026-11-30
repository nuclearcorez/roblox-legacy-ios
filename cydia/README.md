# Roblox Legacy Cydia repository

This directory is the source for the project's APT/Cydia repository.

## Repository URL

After GitHub Pages is enabled and the publishing workflow succeeds, add this source in Cydia:

`https://nuclearcorez.github.io/roblox-legacy-ios/`

## Status

The APT repository publisher is being set up, but there is **no installable Roblox Legacy .deb package yet**. The app source is still research-stage and does not produce a working iOS 6 IPA. The repository index will remain empty until a legitimate, independently built package is added.

Do not put Roblox's proprietary IPA, executable, assets, credentials, session cookies, or signing certificates in this repository.

## Add a package later

1. Build an independently authored Debian package for the target device.
2. Confirm its control metadata uses `Architecture: iphoneos-arm` for the 32-bit iOS 6 target.
3. Place the finished `.deb` in `cydia/debs/`.
4. Push it to the default branch. The publishing workflow regenerates `Packages`, `Packages.gz`, and `Release`, then deploys the APT repository to GitHub Pages.

## Enable GitHub Pages

In the GitHub repository, open **Settings → Pages** and set **Build and deployment → Source** to **GitHub Actions**. Then run the **Publish Cydia Repository** workflow from the Actions tab.

This project is unofficial and is not affiliated with Roblox.
