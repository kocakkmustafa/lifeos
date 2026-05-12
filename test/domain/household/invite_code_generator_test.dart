import 'dart:math';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/household/invite_code_generator.dart';

void main() {
  group('InviteCodeGenerator', () {
    test('emits codes of the form XXX-XXXX', () {
      final g = InviteCodeGenerator();
      final pattern = RegExp(r'^[2-9A-HJ-NP-Z]{3}-[2-9A-HJ-NP-Z]{4}$');
      for (var i = 0; i < 50; i++) {
        final code = g.next();
        expect(pattern.hasMatch(code), isTrue,
            reason: 'code "$code" failed the format check');
      }
    });

    test('never emits visually ambiguous symbols (0, O, I, 1, L)', () {
      final g = InviteCodeGenerator();
      final forbidden = RegExp(r'[01OIL]');
      for (var i = 0; i < 200; i++) {
        final code = g.next();
        expect(forbidden.hasMatch(code), isFalse,
            reason: '"$code" contains a visually ambiguous character');
      }
    });

    test('is deterministic when seeded', () {
      final a = InviteCodeGenerator(random: Random(42));
      final b = InviteCodeGenerator(random: Random(42));
      final aCodes = List.generate(10, (_) => a.next());
      final bCodes = List.generate(10, (_) => b.next());
      expect(aCodes, bCodes);
    });

    test('produces highly distinct codes across many draws', () {
      final g = InviteCodeGenerator();
      final codes = <String>{};
      for (var i = 0; i < 1000; i++) {
        codes.add(g.next());
      }
      // 31^7 ≈ 27e9 so 1000 draws should virtually never collide.
      expect(codes.length, greaterThanOrEqualTo(999));
    });
  });
}
