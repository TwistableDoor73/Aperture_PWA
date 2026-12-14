# aperture_mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Apple Watch companion

The iOS Runner scheme embeds the native SwiftUI Watch app. The signed-in
profile is sent from Flutter to the iPhone's WatchConnectivity session; signing
out clears it on the watch. The watch app currently shows the profile and a
QR code. HealthKit step counting is postponed because the current Personal
Team signing setup does not provide the required HealthKit capability.

To build in Xcode, open `ios/Runner.xcworkspace` and build the `Runner` scheme.
Step counting can be restored when the Watch app has a provisioning profile
that includes HealthKit.
