import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aperture_wearable/core/constants/api_config.dart';
import 'package:aperture_wearable/main.dart';
import 'package:aperture_wearable/models/user_profile.dart';
import 'package:aperture_wearable/screens/wearable_qr_screen.dart';

class MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    throw SocketException('Offline test environment');
  }
}

class MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => MockHttpClient();
}

void main() {
  setUpAll(() {
    HttpOverrides.global = MockHttpOverrides();
  });

  testWidgets('Aperture Wearable smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ApertureWearableApp());

    expect(find.text('Aperture'), findsOneWidget);
    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.qr_code_2));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('qr-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-qr')), findsOneWidget);
  });

  testWidgets('profile QR encodes the connected username URL', (
    WidgetTester tester,
  ) async {
    const user = UserProfile(
      fullName: 'Test User',
      username: 'TwistableDoor73',
      avatarUrl: '',
      followers: 0,
      likes: 0,
      profileUrl: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: WearableQrScreen(user: user, onBack: () {}),
      ),
    );

    expect(
      ApiConfig.profileUrlFor(user.username),
      'https://aperture-taupe.vercel.app/TwistableDoor73',
    );
    expect(
      find.text(ApiConfig.profileUrlFor(user.username)),
      findsOneWidget,
    );
  });
}
