// AI yokken (bayrak kapalı ya da gateway erişilemez) ayarlar "AI" demez:
// hafıza yerel ve onaylı içgörülerden türer (Yönetim kararı 2026-11-02).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _neutralKeys = [
  'settingsRowCoachingTitle',
  'settingsRowCoachingSub',
  'settingsRowMemoryTitle',
  'settingsRowMemorySub',
  'settingsMemoryHeroNoAi',
];

void main() {
  test('nötr etiketler 17 dilde var ve "AI" içermez', () {
    final arbs = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'))
        .toList();
    expect(arbs.length, 17);
    final ai = RegExp(r'\bAI\b|\bKI\b|\bIA\b|yapay zek|人工知能|인공지능|人工智能');
    for (final f in arbs) {
      final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final k in _neutralKeys) {
        expect(m[k], isA<String>(), reason: '${f.path} $k');
        expect(ai.hasMatch(m[k] as String), isFalse, reason: '${f.path} $k');
      }
    }
  });

  test('ayarlar ve hafıza ekranı AI yokken nötr etiketi seçer', () {
    final settings = File(
      'lib/features/settings/settings_screen.dart',
    ).readAsStringSync();
    for (final pair in [
      ('settingsRowMentorPersonaTitle', 'settingsRowCoachingTitle'),
      ('settingsRowAiMemoryTitle', 'settingsRowMemoryTitle'),
    ]) {
      expect(
        RegExp(
          'watchAiAvailable\\(ref\\)\\s*\\?\\s*l10n\\.${pair.$1}\\s*:\\s*l10n\\.${pair.$2}',
        ).hasMatch(settings),
        isTrue,
        reason: pair.$1,
      );
    }
    final memory = File(
      'lib/features/settings/memory_facts_screen.dart',
    ).readAsStringSync();
    expect(memory, contains('l10n.settingsMemoryHeroNoAi'));
  });
}
