import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

// L2-037 · inventory of the old store → new store map. The source tree is
// read only: every @HiveType, Drift table class, brain CellFamily, Hive box
// and settings key must have exactly one entry, and no entry may name
// something that is not there any more.

final _hiveRe = RegExp(
  r'@HiveType\([^)]*\)[^\n]*\n(?:\s*(?://|@)[^\n]*\n)*\s*'
  r'(?:abstract\s+|final\s+)?(?:class|enum)\s+(\w+)',
);
final _driftRe = RegExp(
  r'^class\s+(\w+)\s+extends\s+Table\s*\{',
  multiLine: true,
);

// Hive boxes: the same two patterns as hive_box_exit_inventory_test.dart.
final _boxDeclared = RegExp(
  r"(?:Box|BoxName|boxName|BoxNames)\s*=\s*'([a-z0-9_]+)'",
);
final _boxOpened = RegExp(
  r"(?:openBox|openLazyBox|EncryptedBoxOpener\.open|PersonalBoxes\.open)"
  r"(?:<[^>]*>)?\(\s*'([a-z0-9_]+)'",
);

// Settings keys: preferences, the secure settings box and secure storage.
// Group 1 = literal key, group 2 = identifier (resolved through constants).
final _keyCalls = <RegExp>[
  RegExp(
    r"\b(?:prefs|_prefs|preferences|sp|p|instance)\s*\.\s*"
    r"(?:get|set)(?:String|Bool|Int|Double|StringList)?\(\s*"
    r"(?:'([^'$]+)'|([A-Za-z_][\w.]*))",
  ),
  RegExp(
    r"\b(?:prefs|_prefs|preferences|sp)\s*\.\s*(?:remove|containsKey)\(\s*"
    r"(?:'([^'$]+)'|([A-Za-z_][\w.]*))",
  ),
  RegExp(
    r"(?:readSecureSetting|writeSecureSetting|deleteSecureSetting)\(\s*"
    r"(?:'([^'$]+)'|([A-Za-z_][\w.]*))",
  ),
  RegExp(
    r"\.(?:read|write|delete)\(\s*key:\s*(?:'([^'$]+)'|([A-Za-z_][\w.]*))",
  ),
];
final _constString = RegExp(r"const\s+(?:String\s+)?(\w+)\s*=\s*'([^'$]+)'");
final _constAlias = RegExp(r"const\s+(?:String\s+)?(\w+)\s*=\s*(\w+)\s*;");

/// Keys built at run time, each with the entry that covers it. A new
/// unresolved call fails the test until it is resolved or named here.
const Map<String, String> _dynamicKeys = {
  'core/crypto/sync_key_service.dart:_activeVersionKey':
      'sync key material (per account)',
  'core/crypto/sync_key_service.dart:_keyStorageKey':
      'sync key material (per account)',
  'core/transfer/transfer_keys.dart:name':
      'transfer key material (per transfer)',
  // `HiveService` passes the caller's key through (`String key`).
  'core/storage/hive_service.dart:String': '',
};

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
  expect(out.toSet().length, out.length, reason: 'duplicate name: $re');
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

Set<String> _boxes() {
  final out = <String>{};
  for (final f in _dartFiles()) {
    final text = f.readAsStringSync();
    for (final re in [_boxDeclared, _boxOpened]) {
      for (final m in re.allMatches(text)) {
        out.add(m.group(1)!);
      }
    }
  }
  return out;
}

({Set<String> keys, Set<String> unresolved}) _settingKeys() {
  final files = [for (final f in _dartFiles()) (f.path, f.readAsStringSync())];
  final consts = <String, Set<String>>{};
  final aliases = <String, String>{};
  for (final (_, text) in files) {
    for (final m in _constString.allMatches(text)) {
      (consts[m.group(1)!] ??= {}).add(m.group(2)!);
    }
    for (final m in _constAlias.allMatches(text)) {
      aliases[m.group(1)!] = m.group(2)!;
    }
  }
  Set<String>? resolve(String id) {
    final name = id.split('.').last;
    return consts[name] ?? consts[aliases[name]];
  }

  final keys = <String>{...PersonalMetaBox.keys};
  final unresolved = <String>{};
  for (final (path, text) in files) {
    for (final re in _keyCalls) {
      for (final m in re.allMatches(text)) {
        if (m.group(1) != null) {
          keys.add(m.group(1)!);
          continue;
        }
        final hit = resolve(m.group(2)!);
        if (hit != null) {
          keys.addAll(hit);
        } else {
          unresolved.add('${path.replaceFirst('lib/', '')}:${m.group(2)}');
        }
      }
    }
  }
  return (keys: keys, unresolved: unresolved);
}

Set<String> _names(LegacyStore s) =>
    kLegacyKindMap.where((e) => e.store == s).map((e) => e.name).toSet();

void main() {
  test('no duplicate (store, name)', () {
    final keys = kLegacyKindMap
        .map((e) => '${e.store.name}/${e.name}')
        .toList();
    expect(keys.toSet().length, keys.length);
  });

  test('every @HiveType type has exactly one entry; none extra', () {
    final src = _scan(_hiveRe);
    expect(src, isNotEmpty);
    expect(_names(LegacyStore.hive), src);
  });

  test('every Drift table class has exactly one entry; none extra', () {
    final src = _scan(_driftRe);
    expect(src, isNotEmpty);
    expect(_names(LegacyStore.drift), src);
  });

  test('every brain CellFamily value has exactly one entry; none extra', () {
    final src = _cellFamilies();
    expect(src, isNotEmpty);
    expect(_names(LegacyStore.brain), src);
  });

  test('every Hive box has an entry; none extra', () {
    final src = _boxes();
    expect(src.length, greaterThan(40), reason: 'the scan must not break');
    final named = _names(LegacyStore.box).map((n) => n.split('#').first);
    expect(named.toSet(), src);
  });

  test('a box with parts is split, and every part belongs to a split box', () {
    final entries = kLegacyKindMap.where((e) => e.store == LegacyStore.box);
    final split = {
      for (final e in entries)
        if (e.outcome == LegacyOutcome.split) e.name,
    };
    for (final e in entries.where((e) => e.name.contains('#'))) {
      expect(split, contains(e.name.split('#').first), reason: e.name);
      expect(e.outcome, isNot(LegacyOutcome.split), reason: e.name);
    }
    // Only boxes are split; a split box is covered by parts or by keys.
    for (final e in kLegacyKindMap) {
      if (e.outcome == LegacyOutcome.split) {
        expect(e.store, LegacyStore.box, reason: e.name);
      }
    }
  });

  test('every settings key has an entry; none extra', () {
    final scan = _settingKeys();
    final unknown = scan.unresolved.difference(_dynamicKeys.keys.toSet());
    expect(unknown, isEmpty, reason: 'key built at run time without entry');
    final expected = {
      ...scan.keys,
      for (final v in _dynamicKeys.values)
        if (v.isNotEmpty) v,
    };
    expect(expected.length, greaterThan(40), reason: 'the scan must not break');
    expect(_names(LegacyStore.setting), expected);
  });

  test('every personal meta key has an entry (personal ones not exempt)', () {
    for (final k in PersonalMetaBox.personalKeys) {
      final e = lookupLegacyKind(LegacyStore.setting, k);
      expect(e, isNotNull, reason: k);
      expect(e!.outcome, isNot(LegacyOutcome.exempt), reason: k);
    }
  });

  test('every entry is decided: a kind, the protected area or a reason', () {
    for (final e in kLegacyKindMap) {
      final what = '${e.store.name}/${e.name}';
      expect(e.note, isNot(contains('\n')), reason: '$what: one line');
      switch (e.outcome) {
        case LegacyOutcome.mapped:
          expect(kKindRegistry.containsKey(e.kind), isTrue, reason: what);
          expect(lookupKind(e.kind!, 1), isNotNull, reason: what);
        case LegacyOutcome.protectedArea:
        case LegacyOutcome.exempt:
        case LegacyOutcome.split:
          expect(e.kind, isNull, reason: what);
          expect(e.note.trim(), isNotEmpty, reason: '$what without a reason');
      }
    }
  });

  test('the decisions of the roadmap hold (section 5.1)', () {
    LegacyKindEntry at(LegacyStore s, String n) => lookupLegacyKind(s, n)!;
    // A subscription is a plan; a charge is a separate movement.
    expect(at(LegacyStore.drift, 'Subscriptions').kind, kKindIntent);
    // Stated income is a setting, never a movement.
    expect(
      at(LegacyStore.drift, 'FinanceProfiles').outcome,
      LegacyOutcome.protectedArea,
    );
    // Identity text is a setting; a memory only by the person's choice.
    expect(
      at(LegacyStore.drift, 'LifeProfiles').outcome,
      LegacyOutcome.protectedArea,
    );
    // Profiles of a person are never exempt.
    for (final n in ['UserProfiles', 'HealthProfiles', 'EducationProfiles']) {
      expect(
        at(LegacyStore.drift, n).outcome,
        LegacyOutcome.protectedArea,
        reason: n,
      );
    }
    // Consent history is kept as proof.
    expect(
      at(LegacyStore.setting, 'consent.records.v1').outcome,
      LegacyOutcome.protectedArea,
    );
  });

  test('key material and tokens are exempt, never copied or exported', () {
    for (final n in [
      'lifeos_hive_encryption_key',
      'lifeos_db_active_key_id',
      'mcp.tokens.v1',
      'supabase.auth.token',
      'sync key material (per account)',
      'transfer key material (per transfer)',
    ]) {
      expect(
        lookupLegacyKind(LegacyStore.setting, n)?.outcome,
        LegacyOutcome.exempt,
        reason: n,
      );
    }
  });

  test('lookupLegacyKind finds a known entry, not an unknown one', () {
    expect(
      lookupLegacyKind(LegacyStore.drift, 'FinanceTransactions')?.kind,
      kKindMovement,
    );
    expect(
      lookupLegacyKind(LegacyStore.drift, 'WriteJournals')?.outcome,
      LegacyOutcome.exempt,
    );
    expect(lookupLegacyKind(LegacyStore.hive, 'YokBoyleTip'), isNull);
  });
}
