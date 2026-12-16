// YENİ-69 (a), kurucu kararı 2026-12-16: plan adı "Free" her dilde çevrilir,
// "Premium" ise marka olarak her dilde İngilizce kalır. Ödeme duvarı ve
// karşılama ekranındaki plan başlığı da çevrilmiş adı (miscPaywallFree)
// kullanır; sabit 'Free' kalmaz.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final files = Directory(
    'lib/l10n',
  ).listSync().whereType<File>().where((f) => f.path.endsWith('.arb')).toList();

  test('17 ARB bulunur', () => expect(files.length, 17));

  for (final f in files) {
    final name = f.uri.pathSegments.last;
    if (name == 'app_en.arb') continue;
    test('"Free" plan adı çevrilmiş, "Premium" İngilizce: $name', () {
      final map = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final e in map.entries) {
        if (e.key.startsWith('@') || e.value is! String) continue;
        final v = e.value as String;
        expect(
          RegExp(r'\bFree\b').hasMatch(v),
          isFalse,
          reason: '$name/${e.key}: "$v"',
        );
        // Premium'un yerel yazımları (ör. ko 프리미엄) kullanılmaz.
        expect(
          RegExp('프리미엄|プレミアム|प्रीमियम|بريميوم').hasMatch(v),
          isFalse,
          reason: '$name/${e.key}: "$v"',
        );
      }
    });
  }

  test('plan başlıklarında sabit \'Free\' yok', () {
    for (final path in [
      'lib/features/paywall/paywall_screen.dart',
      'lib/features/onboarding/onboarding_v2_screen.dart',
    ]) {
      final src = File(path).readAsStringSync();
      expect(src.contains("'Free'"), isFalse, reason: path);
    }
  });
}
