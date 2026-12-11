import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/security/password_policy.dart';

void main() {
  group('PasswordPolicy', () {
    test('minimum length is 8 (matches supabase/config.toml)', () {
      expect(PasswordPolicy.minLength, 8);
    });

    test('rejects a 7 character password', () {
      expect(PasswordPolicy.isValid('Abc12!x'), isFalse);
      expect(
        PasswordPolicy.validate('Abc12!x').map((r) => r.id),
        contains('min_length'),
      );
    });

    test('rejects passwords missing letters of either case or digits', () {
      expect(PasswordPolicy.isValid('abcdefg1!'), isFalse); // no upper
      expect(PasswordPolicy.isValid('ABCDEFG1!'), isFalse); // no lower
      expect(PasswordPolicy.isValid('Abcdefgh!'), isFalse); // no digit
    });

    test('accepts a valid password', () {
      expect(PasswordPolicy.isValid('Abcdef1!'), isTrue);
      expect(PasswordPolicy.validate('Abcdef1!'), isEmpty);
    });
  });
}
