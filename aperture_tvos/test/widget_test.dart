import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:aperture_tvos/main.dart';
import 'package:aperture_tvos/providers/gallery_provider.dart';
import 'package:aperture_tvos/screens/home_angular_adapted_screen.dart';
import 'package:aperture_tvos/screens/login_screen.dart';

class MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    throw SocketException('Mock HttpClient Offline');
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

  testWidgets('Aperture TV PWA smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GalleryProvider(),
        child: MaterialApp(
          home: HomeAngularAdaptedScreen(onNavigate: (_) {}),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('APERTURE'), findsWidgets);
    expect(find.text('Explore'), findsWidgets);
  });

  testWidgets('App starts in the real login flow', (WidgetTester tester) async {
    await tester.pumpWidget(const ApertureTVApp());
    await tester.pumpAndSettle();

    expect(find.text('Mobile number, username or email'), findsOneWidget);
    expect(find.text('APERTURE'), findsWidgets);
    expect(find.text('Explore'), findsNothing);
  });

  testWidgets('Login screen does not offer demo fallback', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GalleryProvider(),
        child: MaterialApp(
          home: LoginScreen(onLoginSuccess: () {}),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Mobile number, username or email'), findsOneWidget);
    expect(find.text('Login with demo'), findsNothing);
  });
}
