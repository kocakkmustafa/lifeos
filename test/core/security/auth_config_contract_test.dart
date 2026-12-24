import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/security/password_policy.dart';

/// Returns the value of [key] inside TOML [section] (uncommented lines only).
String? _tomlValue(String toml, String section, String key) {
  var current = '';
  for (final raw in toml.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('#') || line.isEmpty) continue;
    final header = RegExp(r'^\[([^\]]+)\]$').firstMatch(line);
    if (header != null) {
      current = header.group(1)!;
      continue;
    }
    if (current != section) continue;
    final kv = RegExp(r'^(\w+)\s*=\s*(.*)$').firstMatch(line);
    if (kv != null && kv.group(1) == key) return kv.group(2)!.trim();
  }
  return null;
}

void main() {
  final toml = File('supabase/config.toml').readAsStringSync();

  test('server Auth policy: min 8, character classes, secure change', () {
    expect(_tomlValue(toml, 'auth', 'minimum_password_length'), '8');
    expect(
      _tomlValue(toml, 'auth', 'password_requirements'),
      '"lower_upper_letters_digits"',
    );
    expect(_tomlValue(toml, 'auth.email', 'secure_password_change'), 'true');
  });

  // L2-117: what the app's sign-up flow takes for granted. The live project is
  // read back against the same names (release steps), never by this test.
  test('mail confirmation and double-confirmed address change stay on', () {
    expect(_tomlValue(toml, 'auth.email', 'enable_confirmations'), 'true');
    expect(_tomlValue(toml, 'auth.email', 'double_confirm_changes'), 'true');
  });

  // The robot check is switched OFF in the local config on purpose: local
  // and test runs have no site key. It is switched on only in the live
  // project, together with the app's site key (release steps). This test
  // holds the prepared parts, not the switch.
  test('robot check prepared off: Turnstile, secret only from the '
      'environment', () {
    expect(_tomlValue(toml, 'auth.captcha', 'enabled'), 'false');
    expect(_tomlValue(toml, 'auth.captcha', 'provider'), '"turnstile"');
    expect(
      _tomlValue(toml, 'auth.captcha', 'secret'),
      '"env(SUPABASE_AUTH_CAPTCHA_SECRET)"',
    );
  });

  test(
    'sign-in and sign-up attempts per address of the network are limited',
    () {
      final perFiveMinutes = int.parse(
        _tomlValue(toml, 'auth.rate_limit', 'sign_in_sign_ups')!,
      );
      final verifications = int.parse(
        _tomlValue(toml, 'auth.rate_limit', 'token_verifications')!,
      );
      expect(perFiveMinutes, inInclusiveRange(1, 30));
      expect(verifications, inInclusiveRange(1, 30));
    },
  );

  test('client policy is at least as strict as the server policy', () {
    final min = int.parse(_tomlValue(toml, 'auth', 'minimum_password_length')!);
    expect(PasswordPolicy.minLength, greaterThanOrEqualTo(min));
  });
}
