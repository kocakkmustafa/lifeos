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

  // İstisna: dosya + kalıp + satır içeriği + gerekçe. En fazla birkaç; yalnız
  // o dosyadaki o kalıbın o satırı atlanır, başka kalıp/satır yakalanır.
  const exceptions = <({String file, String pattern, String line, String why})>[
    (
      file: 'lib/features/life/domain/services/perma_service.dart',
      pattern: 'achievement',
      line: '/// - Accomplishment (achievement, growth, mastery)',
      // PERMA refah modelinin bilimsel tanımını açıklayan doc yorumu;
      // kullanıcıya ödül değil.
      why: 'PERMA terimi (doc yorumu)',
    ),
  ];

  bool isExcepted(String path, String pattern, String line) => exceptions.any(
    (e) => e.file == path && e.pattern == pattern && e.line == line.trim(),
  );

  test('lib/ altında ödül/rozet/puan/seviye mekaniği kalıbı yok', () {
    final root = Directory('lib');
    expect(root.existsSync(), isTrue);
    final hits = <String>[];
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') && !path.endsWith('.arb')) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        for (final e in patterns.entries) {
          if (e.value.hasMatch(lines[i]) &&
              !isExcepted(path, e.key, lines[i])) {
            hits.add('$path:${i + 1} [${e.key}]');
          }
        }
      }
    }
    expect(hits, isEmpty, reason: 'Ödül mekaniği kalıbı bulundu:\n$hits');
  });

  test('istisna listesi kısa ve gerekçeli', () {
    expect(exceptions.length, lessThanOrEqualTo(3));
    for (final e in exceptions) {
      expect(File(e.file).existsSync(), isTrue, reason: e.file);
      expect(
        File(e.file).readAsLinesSync().map((l) => l.trim()),
        contains(e.line),
        reason: 'İstisna satırı dosyada yok: ${e.file}',
      );
      expect(patterns.containsKey(e.pattern), isTrue);
      expect(e.why.trim(), isNotEmpty);
    }
  });
}
