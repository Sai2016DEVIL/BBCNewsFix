# Building v1.0.0

## Automated build (recommended)

Use GitHub Actions. The workflow selects Xcode 26.6, installs Theos and the iOS 9.3 SDK, compiles for ARMv7 with iOS 6.0 minimum, checks both package identifiers and verifies the app executable and tweak filter plist are inside the generated packages. This is the only build path included with this release.

## Why Xcode 26.6 is pinned

Theos currently documents that Xcode 27 removed `ld-classic`, which can produce 32-bit ARMv7 binaries with lazy-binding behavior that crashes on legacy iOS. Xcode 26.6 or earlier is recommended for 32-bit deployment. Reference: https://theos.dev/docs/32-bit-deployment

## Output

The workflow artifact contains two ARMv7 `.deb` files and a generated flat Cydia/APT repository site (`Packages`, `Packages.gz`, `Release`, `debs/`, and `index.html`). The packages must still be installed and tested on a physical iPhone 4 before claiming device compatibility.
