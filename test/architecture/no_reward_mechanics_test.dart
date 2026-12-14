import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// LIFE-130 / D7: ödül yerine içgörü; rozet/puan/seviye mekaniği eklenmez.
///
/// `lib/` altındaki .dart ve .arb dosyalarını tarar; kullanıcıya ödül
/// mekaniği sunan belirgin kalıpların hiçbiri bulunmamalı. Kalıplar dardır:
/// "badge" ya da "level" tek başına aranmaz (UI rozet çipi, sağlık düzeyi,
/// güvenlik kilidi yanlış pozitiftir).
void main() {
  // Her kalıp: ad -> düzenli ifade (büyük/küçük harf duyarsız).
  final patterns = <String, RegExp>{
    'achievement': RegExp(r'achievement', caseSensitive: false),
    'reward points': RegExp(
      r'reward[ _]?points?|rewardpoints?',
      caseSensitive: false,
    ),
    'xp': RegExp(r'\bxp\b|xp_?points?|xpPoints?', caseSensitive: false),
    'level up': RegExp(r'level[ _]?up', caseSensitive: false),
    'badge as reward': RegExp(
      r'unlock[ _]?badge|earned[ _]?badge|badge[ _]?earned|earn(ed)? a badge',
      caseSensitive: false,
    ),
    // `\b` ile: "hypertrophy" eşleşmesin.
    'trophy': RegExp(r'\btrophy\b|\btrophies\b', caseSensitive: false),
    'confetti': RegExp(r'confetti', caseSensitive: false),
    'leaderboard': RegExp(r'leaderboard', caseSensitive: false),
    'tr ödül/rozet': RegExp(
      r'rozet kazan|ödül kazan|başarım|basarim',
      caseSensitive: false,
    ),
  };

  // İstisna: dosya -> gerekçe. En fazla birkaç; her biri açıklanmış.
  const exceptions = <String, String>{
    // PERMA refah modelinin "Accomplishment (achievement, growth, mastery)"
    // tanımı: bilimsel terimi açıklayan doc yorumu, kullanıcıya ödül değil.
    'lib/features/life/domain/services/perma_service.dart': 'PERMA terimi',
  };

  test('lib/ altında ödül/rozet/puan/seviye mekaniği kalıbı yok', () {
    final root = Directory('lib');
    expect(root.existsSync(), isTrue);
    final hits = <String>[];
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') && !path.endsWith('.arb')) continue;
      if (exceptions.containsKey(path)) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        for (final e in patterns.entries) {
          if (e.value.hasMatch(lines[i])) {
            hits.add('$path:${i + 1} [${e.key}]');
          }
        }
      }
    }
    expect(hits, isEmpty, reason: 'Ödül mekaniği kalıbı bulundu:\n$hits');
  });

  test('istisna listesi kısa ve gerekçeli', () {
    expect(exceptions.length, lessThanOrEqualTo(3));
    for (final e in exceptions.entries) {
      expect(File(e.key).existsSync(), isTrue, reason: e.key);
      expect(e.value.trim(), isNotEmpty);
    }
  });
}
