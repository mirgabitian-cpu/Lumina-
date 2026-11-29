# Lumina

Lumina is a local-only iOS companion for inspecting and organizing selected JSON, plist, and `.tendies` files. It does not modify iOS, execute imported data, connect to device services, or apply presets.

## Build on macOS

Requirements: Xcode 16.4 or later, XcodeGen, and iOS 17 SDK.

```sh
cd Lumina
xcodegen generate
open Lumina.xcodeproj
```

For a local device build, select a development team in Xcode and archive/sign the app with your own Apple Developer account. The GitHub Actions workflow builds an **unsigned** IPA on a macOS runner; it is an artifact for signing, not directly installable as-is.

## File handling

Imported copies are stored under the app's protected Documents/LuminaImports directory. JSON and plist files are parsed as data for inspection. `.tendies` files are archived without interpretation. No imported file is executed or applied to system settings.
