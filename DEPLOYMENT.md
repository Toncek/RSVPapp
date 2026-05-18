# Deployment Guidelines for Jules

## Overview
To deploy the high-performance RSVP rendering engine natively, use the standard Flutter deployment pipelines. The application uses complex off-thread isolates (`compute()`) and RepaintBoundaries which compile smoothly into AOT binaries.

## Build Commands

### Android
To compile a production-ready binary distribution package (AAB) for the Google Play Store:
```bash
flutter build appbundle --release
```

To compile a standard APK for direct sideloading or manual testing:
```bash
flutter build apk --release
```

### iOS
To compile an IPA for Apple TestFlight or App Store deployment:
```bash
flutter build ipa --release
```
*(Note: Requires a valid macOS environment with Xcode and provisioning profiles configured).*

## Performance Verification
Before distributing the release candidate, verify that zero rendering jank occurs at up to 1200 WPM on a physical device. Run the profiler using:
```bash
flutter run --profile
```
Check the DevTools performance timeline to ensure frame rendering times remain strictly under 16ms (60Hz) or 8ms (120Hz).
