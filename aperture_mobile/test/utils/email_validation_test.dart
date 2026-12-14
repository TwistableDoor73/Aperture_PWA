import 'package:flutter_test/flutter_test.dart';
import 'package:aperture_mobile/utils/email_validation.dart';

void main() {
  group('validateEmail', () {
    test('requires a value', () {
      expect(validateEmail(null), 'Required');
      expect(validateEmail('   '), 'Required');
    });

    test('rejects values that are not email addresses', () {
      expect(validateEmail('username'), 'Enter a valid email address');
      expect(validateEmail('user@example'), 'Enter a valid email address');
      expect(validateEmail('5551234567'), 'Enter a valid email address');
    });

    test('accepts a valid email with surrounding whitespace', () {
      expect(validateEmail(' user@example.com '), isNull);
    });
  });
}
