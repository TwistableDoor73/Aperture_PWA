import 'package:flutter_test/flutter_test.dart';

import 'package:aperture_mobile/main.dart';

void main() {
  testWidgets('App boots', (WidgetTester tester) async {
    await tester.pumpWidget(const ApertureApp());
    expect(find.byType(ApertureApp), findsOneWidget);
  });
}
