# Buo iOS UI prototype

This repository contains two SwiftUI apps: **Buo** and **Buo+** (companion). The current implementation is a UI-only prototype with sample in-memory data. Buttons and settings only change local preview state; it does not install/sign apps, create a VPN, enable JIT, manipulate app containers, load tweaks, or configure device services. Do not treat the demo screens or displayed sample status as real device state.

## Requirements

- macOS with Xcode and the iOS Simulator SDK
- XcodeGen (`brew install xcodegen`)
- The project declares an iOS **27.0** deployment target in `project.yml`. A local Xcode must include an SDK/toolchain that accepts iOS 27; otherwise Xcode will report the target/SDK is unsupported. Do not silently lower the deployment target to make an older Xcode build.

## Generate and build

From the repository root:

```sh
xcodegen generate --spec project.yml
xcodebuild -project Buo.xcodeproj -scheme Buo \
  -sdk iphonesimulator -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
xcodebuild -project Buo.xcodeproj -scheme BuoCompanion \
  -sdk iphonesimulator -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

The GitHub Actions workflow at `.github/workflows/ios-simulator-build.yml` runs the same unsigned simulator builds on macOS after pushes to `main`/`master`, pull requests, and manual dispatch. It prints the hosted Xcode and simulator SDK versions first. The hosted runner may not yet provide an SDK supporting iOS 27; if so, the build will fail at target validation until Apple/GitHub provide a compatible Xcode runner. This workflow deliberately does not create signed/device builds, provisioning profiles, IPA artifacts, or releases.

## Before device testing / release

On a Mac with an iOS 27-capable Xcode: generate the project, build both schemes for a simulator, resolve any compiler/SDK diagnostics, and launch both apps in the simulator to smoke-test navigation, layout, and accessibility. Review generated app-group entitlements and replace the sample bundle identifiers/group identifier with identifiers owned by the developer before any signing. A real device build requires an Apple signing team, valid provisioning/profile/entitlement setup, and explicit product-level decisions. None of those credentials or capabilities are configured here. No commit or push was made as part of the pre-PC work.
