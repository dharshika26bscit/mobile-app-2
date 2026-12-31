import 'package:flutter_test/flutter_test.dart';
import 'package:splitra/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validates full name', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('A'), isNotNull);
      expect(Validators.validateName('Dharshika'), isNull);
    });

    test('validates email format', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('user@splitra.app'), isNull);
    });

    test('validates registration password strength rules', () {
      expect(Validators.validatePassword(''), isNotNull);
      expect(Validators.validatePassword('abc12'), isNotNull);
      expect(Validators.validatePassword('abcdefgh'), isNotNull);
      expect(Validators.validatePassword('Splitra1'), isNull);
    });

    test('validates confirm password matches password', () {
      expect(Validators.validateConfirmPassword('', 'Splitra1'), isNotNull);
      expect(
        Validators.validateConfirmPassword('Splitra2', 'Splitra1'),
        isNotNull,
      );
      expect(Validators.validateConfirmPassword('Splitra1', 'Splitra1'), isNull);
    });

    test('computes password strength scores accurately', () {
      expect(Validators.passwordStrength(''), 0);
      expect(Validators.passwordStrength('abcdefgh'), 1);
      expect(Validators.passwordStrength('Splitra1'), 2);
      expect(Validators.passwordStrength('Splitra@2026'), 3);
    });
  });
}
