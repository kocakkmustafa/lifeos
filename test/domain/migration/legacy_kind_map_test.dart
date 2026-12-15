import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

// YENİ-14a · eski tip → çekirdek tür eşleme tablosunun envanter testi.
// Kaynak ağacı salt-okur taranır; her @HiveType, her Drift tablo sınıfı ve her
// Brain CellFamily değeri tabloda TAM bir kez bulunmalıdır.

final _hiveRe = RegExp(
  r'@HiveType\([^)]*\)[^\n]*\n(?:\s*(?://|@)[^\n]*\n)*\s*'
  r'(?:abstract\s+|final\s+)?(?:class|enum)\s+(\w+)',
);
final _driftRe = RegExp(
  r'^class\s+(\w+)\s+extends\s+Table\s*\{',
  multiLine: true,
);

Iterable<File> _dartFiles() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'));

Set<String> _scan(RegExp re) {
  final out = <String>[];
  for (final f in _dartFiles()) {
    for (final m in re.allMatches(f.readAsStringSync())) {
      out.add(m.group(1)!);
    }
  }
  expect(out.toSet().length, out.length, reason: 'kaynakta yinelenen ad: $re');
  return out.toSet();
}

Set<String> _cellFamilies() {
  final src = File('lib/features/brain/domain/cell.dart').readAsStringSync();
  final body = RegExp(
    r'enum CellFamily \{([^}]*)\}',
  ).firstMatch(src)!.group(1)!;
  return RegExp(r'^\s*(\w+),', multiLine: true)
      .allMatches(body.replaceAll(RegExp(r'///[^\n]*'), ''))
      .map((m) => m.group(1)!)
      .toSet();
}

Set<String> _names(LegacyStore s) =>
    kLegacyKindMap.where((e) => e.store == s).map((e) => e.name).toSet();

void main() {
  test('tabloda yinelenen (depo, ad) yok', () {
    final keys = kLegacyKindMap
        .map((e) => '${e.store.name}/${e.name}')
        .toList();
    expect(keys.toSet().length, keys.length);
  });

  test('her @HiveType tipi tabloda tam bir kez; fazla/eksik yok', () {
    final src = _scan(_hiveRe);
    expect(src, isNotEmpty);
    expect(_names(LegacyStore.hive), src);
  });

  test('her Drift tablo sınıfı tabloda tam bir kez; fazla/eksik yok', () {
    final src = _scan(_driftRe);
    expect(src, isNotEmpty);
    expect(_names(LegacyStore.drift), src);
  });

  test('her Brain CellFamily değeri tabloda tam bir kez; fazla/eksik yok', () {
    final src = _cellFamilies();
    expect(src, isNotEmpty);
    expect(_names(LegacyStore.brain), src);
  });

  test('her hedef kind kayıt defterinde var; sonuç alanları tutarlı', () {
    for (final e in kLegacyKindMap) {
      switch (e.outcome) {
        case LegacyOutcome.mapped:
          expect(
            kKindRegistry.containsKey(e.kind),
            isTrue,
            reason: '${e.store.name}/${e.name} → ${e.kind}',
          );
          expect(lookupKind(e.kind!, 1), isNotNull);
        case LegacyOutcome.excluded:
        case LegacyOutcome.needsDecision:
          expect(e.kind, isNull, reason: e.name);
          expect(e.note.trim(), isNotEmpty, reason: '${e.name} gerekçesiz');
      }
    }
  });

  test('lookupLegacyKind bilinen girişi bulur, bilinmeyeni bulmaz', () {
    expect(
      lookupLegacyKind(LegacyStore.drift, 'FinanceTransactions')?.kind,
      kKindMovement,
    );
    expect(
      lookupLegacyKind(LegacyStore.drift, 'WriteJournals')?.outcome,
      LegacyOutcome.excluded,
    );
    expect(
      lookupLegacyKind(LegacyStore.drift, 'WriteJournalSteps')?.outcome,
      LegacyOutcome.excluded,
    );
    expect(lookupLegacyKind(LegacyStore.hive, 'YokBoyleTip'), isNull);
  });
}
