import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

// L2-037 · inventory of the old store → new store map. The source tree is
// read only: every @HiveType, Drift table class, brain CellFamily, Hive box
// and settings key must have exactly one entry, no entry may name something
// that is not there any more, and removing any single entry turns it red.

final _hiveRe = RegExp(
  r'@HiveType\([^)]*\)[^\n]*\n(?:\s*(?://|@)[^\n]*\n)*\s*'
  r'(?:abstract\s+|final\s+)?(?:class|enum)\s+(\w+)',
);
final _driftRe = RegExp(
  r'^class\s+(\w+)\s+extends\s+Table\s*\{',
  multiLine: true,
);

// Hive boxes. Group 1 = literal name, group 2 = identifier (resolved through
// the constants of the same file, or `Class.name` statics).
final _boxDeclared = RegExp(
  r"(?:Box|BoxName|boxName|BoxNames)\s*=\s*'([a-z0-9_]+)'",
);
final _boxCalls = RegExp(
  r"(?:openBox|openLazyBox|EncryptedBoxOpener\.open|PersonalBoxes\.open|"
  r"Hive\.box|Hive\.lazyBox|Hive\.isBoxOpen|Hive\.boxExists|"
  r"_openMapBox|_openDynamicBox|\bOwnedBox)"
  r"(?:<[^>(]*>)?\(\s*(?:'([^']+)'|([A-Za-z_][\w.]*))",
);

/// Box arguments that are not a constant, each with its reason. A new
/// unresolved argument fails the test until it is resolved or named here.
const Map<String, String> _dynamicBoxes = {
  'core/security/encrypted_box_opener.dart:name':
      'generic opener; its callers name the box',
  'core/security/encrypted_box_opener.dart:\'\${name}__enc\'':
      'encrypted twin <name>__enc of a scanned box',
  'core/security/encrypted_box_opener.dart:stagingName':
      'staging copy of a scanned box during re-encryption',
  'core/transfer/transfer_restore_service.dart:name':
      'loop over registered box names; each is scanned at its declaration',
  'core/storage/hive_service.dart:String':
      'parameter list of the box opener declaration',
  'core/storage/hive_service.dart:name':
      'generic opener; its callers name the box',
  'core/storage/hive_service.dart:entry.value':
      'loop over registered box names; each is scanned at its declaration',
  'core/storage/hive_service.dart:boxName':
      'loop over registered box names; each is scanned at its declaration',
  'core/storage/personal_boxes.dart:name':
      'generic opener; its callers name the box',
  'core/storage/owned_record_stores.dart:name':
      'generic opener; its callers name the box',
  'core/storage/owned_box.dart:this.name':
      'OwnedBox constructor; its instances name the box',
  'core/storage/owned_box.dart:name':
      'generic opener; its callers name the box',
  'core/storage/owned_box.dart:\'\${name}__enc\'':
      'encrypted twin <name>__enc of a scanned box',
  'core/storage/owned_view.dart:_store.name':
      'view of an OwnedBox; the store names the box',
  'core/storage/owned_boxes.dart:name':
      'loop over registered box names; each is scanned at its declaration',
  'core/storage/legacy_plain_migration.dart:name':
      'loop over registered box names; each is scanned at its declaration',
  'core/storage/legacy_plain_migration.dart:\'\${name}__enc\'':
      'encrypted twin <name>__enc of a scanned box',
  'core/export/full_export_service.dart:name':
      'loop over registered box names; each is scanned at its declaration',
  'core/export/full_export_service.dart:ad':
      'loop over registered box names; each is scanned at its declaration',
  'core/services/account_deletion_service.dart:name':
      'loop over registered box names; each is scanned at its declaration',
  'core/services/account_deletion_service.dart:\'\${name}__enc\'':
      'encrypted twin <name>__enc of a scanned box',
  'features/finance/data/finance_owner_purge.dart:name':
      'loop over registered box names; each is scanned at its declaration',
  'data/repositories/hive_data_executor.dart:n':
      'loop over registered box names; each is scanned at its declaration',
  'data/repositories/hive_data_executor.dart:name':
      'loop over registered box names; each is scanned at its declaration',
};

// Settings keys: preferences, the secure settings box and secure storage.
// Group 1 = literal key, group 2 = identifier.
final _prefsCalls = <RegExp>[
  RegExp(
    r"\b(?:prefs|_prefs|preferences|sp|p|instance)\s*\.\s*"
    r"(?:get|set)(?:String|Bool|Int|Double|StringList)?\(\s*"
    r"(?:'([^']+)'|([A-Za-z_][\w.]*))",
  ),
  RegExp(
    r"\b(?:prefs|_prefs|preferences|sp)\s*\.\s*(?:remove|containsKey)\(\s*"
    r"(?:'([^']+)'|([A-Za-z_][\w.]*))",
  ),
  RegExp(r"\.(?:read|write|delete)\(\s*key:\s*(?:'([^']+)'|([A-Za-z_][\w.]*))"),
];
final _secureSettingCall = RegExp(
  r"(?:readSecureSetting|writeSecureSetting|deleteSecureSetting)\(\s*"
  r"(?:'([^']+)'|([A-Za-z_][\w.]*))",
);

/// Keys built at run time (`file:identifier` or `file:'literal'`), each with
/// the entry name that covers it. A new unresolved call fails the test until
/// it is resolved or named here.
const Map<String, String> _dynamicKeys = {
  'core/crypto/sync_key_service.dart:_activeVersionKey':
      'sync key material (per account)',
  'core/crypto/sync_key_service.dart:_keyStorageKey':
      'sync key material (per account)',
  'core/transfer/transfer_keys.dart:name':
      'transfer key material (per transfer)',
  'core/storage/gratitude_journal_store.dart:key': 'gratitude_<day>_l<n>',
  'core/services/memory_category_preferences.dart:key':
      'memory.sensitive.<category>',
  'core/database/encryption_key_manager.dart:\'\$_keyPrefix\$activeId\'':
      'lifeos_db_key_<id>',
  'core/services/provider_credential_store.dart:key':
      'lifeos.provider_credential.v1.<suffix>',
  'core/crypto/sync_device_key_service.dart:key':
      'lifeos.sync_recovery.device_key.v1.<binding>',
  'core/database/encryption_key_manager.dart:\'\$_keyPrefix\$version\'':
      'lifeos_db_key_<id>',
  'core/database/encryption_key_manager.dart:\'\$_keyPrefix\$nextId\'':
      'lifeos_db_key_<id>',
  'core/database/encryption_key_manager.dart:key': 'lifeos_db_key_<id>',
  'features/settings/domain/mcp_connect_service.dart:_key': 'mcp.key.<tokenId>',
};

/// Wrappers that pass the caller's key through; their callers are scanned
/// by the same patterns, so the wrapper itself names no key.
const Map<String, String> _passThrough = {
  'core/storage/hive_service.dart:key':
      'writeSecureSetting(key) inside the secure settings wrapper',
  'core/integrity/failure_journal.dart:key':
      'failure journal wrapper; callers pass its _key* constants',
  'core/storage/hive_service.dart:String':
      'parameter list of read/write/deleteSecureSetting',
  'core/storage/private_preferences_erasure.dart:key':
      'erasure loop over keys already present; names no key',
  'core/privacy/consent_store.dart:key':
      'loop over recordsKey, unreadableKey, syncedKey of the same file',
};

/// Keys reached through an injected reader (no scanned call), each with the
/// file that holds its constant.
const Map<String, String> _indirectKeys = {
  'chat_pending_notes_v1': 'lib/core/storage/hive_service.dart',
};

typedef _Src = ({String path, String text});

final List<_Src> _files = [
  for (final f
      in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
          ))
    (path: f.path.replaceFirst('lib/', ''), text: f.readAsStringSync()),
];

final _constDecl = RegExp(
  r"^([ \t]*)(?:static\s+)?const\s+(?:String\s+)?(\w+)\s*=\s*"
  r"(?:'([^'$]+)'|([A-Za-z_][\w.]*))\s*;",
  multiLine: true,
);
final _classDecl = RegExp(
  r'^(?:abstract\s+|final\s+|sealed\s+|base\s+)*'
  r'(?:class|mixin|enum|extension)\s+(\w+)',
  multiLine: true,
);

/// Constants of one file (`name` → literal or identifier) and of all files
/// as `Class.name` and public top-level names.
class _Consts {
  final perFile = <String, Map<String, String>>{};
  final qualified = <String, String>{};
  final topLevel = <String, List<String>>{};
  final fileOf = <String, String>{};

  _Consts() {
    for (final f in _files) {
      final local = perFile[f.path] = {};
      final classes = _classDecl.allMatches(f.text).toList();
      for (final m in _constDecl.allMatches(f.text)) {
        final value = m.group(3) != null ? "'${m.group(3)}'" : m.group(4)!;
        final name = m.group(2)!;
        local[name] = value;
        if (m.group(1)!.isEmpty) {
          if (!name.startsWith('_')) {
            (topLevel[name] ??= []).add(value);
            fileOf[name] = f.path;
          }
        } else {
          final before = classes.where((c) => c.start < m.start);
          if (before.isEmpty) continue;
          final owner = before.last;
          qualified['${owner.group(1)}.$name'] = value;
          fileOf['${owner.group(1)}.$name'] = f.path;
        }
      }
    }
  }

  /// Literal of [id] seen from [path]; null when it is not a constant.
  String? resolve(String path, String id, [int depth = 0]) {
    if (depth > 8) return null;
    String? raw;
    var from = path;
    if (id.contains('.')) {
      raw = qualified[id];
      from = fileOf[id] ?? path;
    } else {
      raw = perFile[path]?[id];
      if (raw == null && (topLevel[id]?.length ?? 0) == 1) {
        raw = topLevel[id]!.single;
        from = fileOf[id]!;
      }
    }
    if (raw == null) return null;
    if (raw.startsWith("'")) return raw.substring(1, raw.length - 1);
    return resolve(from, raw, depth + 1);
  }
}

final _consts = _Consts();

/// Names found by [calls]; unresolved arguments as `file:argument`.
({Set<String> found, Set<String> unresolved}) _scanCalls(
  Iterable<RegExp> calls,
) {
  final found = <String>{};
  final unresolved = <String>{};
  for (final f in _files) {
    for (final re in calls) {
      for (final m in re.allMatches(f.text)) {
        final lit = m.group(1);
        if (lit != null && !lit.contains(r'$')) {
          found.add(lit);
          continue;
        }
        final id = lit != null ? "'$lit'" : m.group(2)!;
        final hit = lit != null ? null : _consts.resolve(f.path, id);
        if (hit != null) {
          found.add(hit);
        } else {
          unresolved.add('${f.path}:$id');
        }
      }
    }
  }
  return (found: found, unresolved: unresolved);
}

Set<String> _scan(RegExp re) {
  final out = <String>[];
  for (final f in _files) {
    for (final m in re.allMatches(f.text)) {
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

typedef _Inv = ({
  Set<String> hive,
  Set<String> drift,
  Set<String> brain,
  Set<String> boxes,
  Set<String> settings,
  Set<String> secureSettings,
});

_Inv _inventory() {
  final boxes = _scanCalls([_boxCalls]);
  final unknownBoxes = boxes.unresolved.difference(_dynamicBoxes.keys.toSet());
  expect(unknownBoxes, isEmpty, reason: 'box argument without a name');
  final declared = {
    for (final f in _files)
      for (final m in _boxDeclared.allMatches(f.text)) m.group(1)!,
  };
  final prefs = _scanCalls(_prefsCalls);
  final secure = _scanCalls([_secureSettingCall]);
  final unknownKeys = {
    ...prefs.unresolved,
    ...secure.unresolved,
  }.difference({..._dynamicKeys.keys, ..._passThrough.keys});
  expect(unknownKeys, isEmpty, reason: 'key built at run time without entry');
  final seen = {...boxes.unresolved, ...prefs.unresolved, ...secure.unresolved};
  final stale = {
    ..._dynamicBoxes.keys,
    ..._dynamicKeys.keys,
    ..._passThrough.keys,
  }.difference(seen);
  expect(stale, isEmpty, reason: 'listed dynamic argument not in the code');
  for (final v in [..._dynamicBoxes.values, ..._passThrough.values]) {
    expect(v.trim(), isNotEmpty, reason: 'dynamic argument without reason');
  }
  for (final MapEntry(:key, :value) in _indirectKeys.entries) {
    expect(File(value).readAsStringSync(), contains("'$key'"), reason: key);
  }
  return (
    hive: _scan(_hiveRe),
    drift: _scan(_driftRe),
    brain: _cellFamilies(),
    boxes: {...declared, ...boxes.found},
    settings: {
      ...PersonalMetaBox.keys,
      ...prefs.found,
      ...secure.found,
      ..._dynamicKeys.values,
      ..._indirectKeys.keys,
    },
    secureSettings: {...secure.found, ..._indirectKeys.keys},
  );
}

/// Every reason [map] does not match [inv]; empty when it does.
List<String> _problems(List<LegacyKindEntry> map, _Inv inv) {
  final out = <String>[];
  Set<String> names(LegacyStore s) =>
      map.where((e) => e.store == s).map((e) => e.name).toSet();
  void same(String what, Set<String> got, Set<String> want) {
    final missing = want.difference(got);
    final extra = got.difference(want);
    if (missing.isNotEmpty) out.add('$what without entry: $missing');
    if (extra.isNotEmpty) out.add('$what entry for nothing: $extra');
  }

  same('hive type', names(LegacyStore.hive), inv.hive);
  same('drift table', names(LegacyStore.drift), inv.drift);
  same('cell family', names(LegacyStore.brain), inv.brain);
  same(
    'box',
    names(LegacyStore.box).where((n) => !n.contains('#')).toSet(),
    inv.boxes,
  );
  same('settings key', names(LegacyStore.setting), inv.settings);

  // A split names its parts; every part exists, and every `box#part` and
  // every cell family is named by exactly one split.
  final named = <String>[];
  for (final e in map.where((e) => e.outcome == LegacyOutcome.split)) {
    if (e.parts.isEmpty) out.add('split ${e.name} without parts');
    for (final p in e.parts) {
      named.add('${e.partStore!.name}/$p');
      if (!names(e.partStore!).contains(p)) {
        out.add('part $p of ${e.name} has no entry');
      }
      if (e.partStore == LegacyStore.box && !p.startsWith('${e.name}#')) {
        out.add('part $p does not belong to box ${e.name}');
      }
    }
  }
  if (named.toSet().length != named.length) out.add('part named twice');
  for (final e in map) {
    final isPart =
        (e.store == LegacyStore.box && e.name.contains('#')) ||
        e.store == LegacyStore.brain;
    if (isPart && !named.contains('${e.store.name}/${e.name}')) {
      out.add('part ${e.name} is named by no split');
    }
  }
  for (final p in inv.secureSettings) {
    final ss = map.where((e) => e.name == 'secure_settings');
    if (ss.isEmpty || !ss.single.parts.contains(p)) {
      out.add('secure settings key $p not a part of secure_settings');
    }
  }
  final pm = map.where((e) => e.name == 'app_meta_personal');
  if (pm.isEmpty ||
      !pm.single.parts.toSet().containsAll(PersonalMetaBox.keys)) {
    out.add('app_meta_personal does not name every personal meta key');
  }
  return out;
}

/// Reasons a mapped [e] would lose a field; empty when it carries all.
List<String> _lossOf(LegacyKindEntry e) {
  final spec = e.kind == null ? null : lookupKind(e.kind!, 1);
  if (spec == null) return ['unknown kind ${e.kind}'];
  final out = <String>[];
  if (e.carries.isEmpty) out.add('no field list');
  final targets = {
    for (final f in spec.fields) f.name,
    ...kLegacyEnvelopeFields,
  };
  for (final MapEntry(:key, :value) in e.carries.entries) {
    if (!targets.contains(value)) out.add('$key → $value is not a field');
  }
  for (final f in spec.requiredFields) {
    if (!e.carries.containsValue(f.name)) out.add('${f.name} not filled');
  }
  return out;
}

void main() {
  late final _Inv inv;
  setUpAll(() => inv = _inventory());

  test('no duplicate (store, name)', () {
    final keys = kLegacyKindMap
        .map((e) => '${e.store.name}/${e.name}')
        .toList();
    expect(keys.toSet().length, keys.length);
  });

  test('the scans do not break', () {
    expect(inv.hive, isNotEmpty);
    expect(inv.drift, isNotEmpty);
    expect(inv.brain, isNotEmpty);
    expect(inv.boxes.length, greaterThan(40));
    expect(inv.settings.length, greaterThan(40));
    expect(inv.boxes, contains('health_v2_cache'));
    expect(inv.boxes, contains('lifeos'));
  });

  test('every type, table, family, box and key has an entry; none extra', () {
    expect(_problems(kLegacyKindMap, inv), isEmpty);
  });

  test('removing any single entry makes the inventory check fail', () {
    for (var i = 0; i < kLegacyKindMap.length; i++) {
      final less = [...kLegacyKindMap]..removeAt(i);
      final e = kLegacyKindMap[i];
      expect(
        _problems(less, inv),
        isNotEmpty,
        reason: 'without ${e.store.name}/${e.name}',
      );
    }
  });

  test('each split has parts; removing one part entry fails the check', () {
    final splits = kLegacyKindMap.where(
      (e) => e.outcome == LegacyOutcome.split,
    );
    expect(splits, isNotEmpty);
    for (final s in splits) {
      expect(s.parts, isNotEmpty, reason: s.name);
      for (final p in s.parts) {
        final less = kLegacyKindMap
            .where((e) => !(e.store == s.partStore && e.name == p))
            .toList();
        expect(less.length, kLegacyKindMap.length - 1, reason: p);
        expect(_problems(less, inv), isNotEmpty, reason: '${s.name}: $p');
      }
    }
  });

  test('every personal meta key has an entry (personal ones not exempt)', () {
    for (final k in PersonalMetaBox.personalKeys) {
      final e = lookupLegacyKind(LegacyStore.setting, k);
      expect(e, isNotNull, reason: k);
      expect(e!.outcome, isNot(LegacyOutcome.exempt), reason: k);
      expect(e.ownerSource, LegacyOwnerSource.scopeKey, reason: k);
    }
    // The other keys of the box are device-wide (bare keys).
    for (final k in PersonalMetaBox.keys.difference(
      PersonalMetaBox.personalKeys,
    )) {
      final e = lookupLegacyKind(LegacyStore.setting, k)!;
      expect(e.ownerSource, LegacyOwnerSource.device, reason: k);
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
          expect(e.carries, isEmpty, reason: what);
          expect(e.note.trim(), isNotEmpty, reason: '$what without a reason');
      }
    }
  });

  test('a mapped entry carries every old field without loss', () {
    for (final e in kLegacyKindMap.where(
      (e) => e.outcome == LegacyOutcome.mapped,
    )) {
      expect(_lossOf(e), isEmpty, reason: '${e.store.name}/${e.name}');
    }
    // The check itself: a lossy or empty field list is caught.
    const lossy = LegacyKindEntry.mapsTo(
      LegacyStore.drift,
      'X',
      kKindIntent,
      carries: {'title': 'title', 'monthlyLimit': 'limit'},
    );
    expect(_lossOf(lossy), isNotEmpty);
    const empty = LegacyKindEntry.mapsTo(
      LegacyStore.drift,
      'Y',
      kKindIntent,
      carries: {},
    );
    expect(_lossOf(empty), isNotEmpty);
    const whole = LegacyKindEntry.mapsTo(
      LegacyStore.drift,
      'Z',
      kKindIntent,
      carries: {'id': 'id', 'title': 'title', 'status': 'status'},
    );
    expect(_lossOf(whole), isEmpty);
  });

  test('intent-like targets and plans that drop fields are protected', () {
    for (final n in [
      'DietTargets',
      'HydrationTargets',
      'SleepTargets',
      'FinanceBudgets',
      'FinanceGoals',
      'Subscriptions',
      'AssetReminders',
      'LongTermGoals',
    ]) {
      expect(
        lookupLegacyKind(LegacyStore.drift, n)?.outcome,
        LegacyOutcome.protectedArea,
        reason: n,
      );
    }
    for (final n in ['DailyMed', 'DailyMeal']) {
      expect(
        lookupLegacyKind(LegacyStore.hive, n)?.outcome,
        LegacyOutcome.protectedArea,
        reason: n,
      );
    }
  });

  test('every entry has an owner source; defaults by store', () {
    for (final e in kLegacyKindMap) {
      expect(LegacyOwnerSource.values, contains(e.ownerSource), reason: e.name);
    }
    LegacyOwnerSource at(LegacyStore s, String n) =>
        lookupLegacyKind(s, n)!.ownerSource;
    expect(at(LegacyStore.drift, 'DietTargets'), LegacyOwnerSource.device);
    expect(at(LegacyStore.drift, 'RoutineLogs'), LegacyOwnerSource.parentRow);
    expect(at(LegacyStore.drift, 'Routines'), LegacyOwnerSource.ownerColumn);
    expect(at(LegacyStore.drift, 'Cells'), LegacyOwnerSource.ownerStamp);
    expect(at(LegacyStore.brain, 'event'), LegacyOwnerSource.ownerStamp);
    expect(at(LegacyStore.box, 'app_meta'), LegacyOwnerSource.device);
    expect(at(LegacyStore.box, 'secure_settings'), LegacyOwnerSource.device);
    expect(at(LegacyStore.box, 'today_focus'), LegacyOwnerSource.scopeKey);
    expect(
      at(LegacyStore.box, 'app_meta#userProfile'),
      LegacyOwnerSource.device,
    );
    expect(
      at(LegacyStore.box, 'finance_daily_entries'),
      LegacyOwnerSource.ownerColumn,
    );
  });

  test('an unclaimed or device value never becomes a normal record', () {
    const mapped = LegacyKindEntry.mapsTo(
      LegacyStore.box,
      'm',
      kKindIntent,
      carries: {'title': 'title', 'status': 'status'},
    );
    const mappedDevice = LegacyKindEntry.mapsTo(
      LegacyStore.setting,
      'd',
      kKindIntent,
      carries: {'title': 'title', 'status': 'status'},
    );
    expect(mappedDevice.ownerSource, LegacyOwnerSource.device);
    expect(targetFor(mapped, ''), LegacyOutcome.protectedArea);
    expect(targetFor(mapped, 'acct:x'), LegacyOutcome.mapped);
    expect(targetFor(mapped, 'guest'), LegacyOutcome.mapped);
    expect(targetFor(mapped, 'acct:'), LegacyOutcome.protectedArea);
    expect(targetFor(mappedDevice, 'acct:x'), LegacyOutcome.protectedArea);
    expect(heldOwnerRef(mappedDevice, 'acct:x'), '');
    expect(heldOwnerRef(mapped, 'acct:x'), 'acct:x');
    for (final e in kLegacyKindMap) {
      expect(targetFor(e, ''), isNot(LegacyOutcome.mapped), reason: e.name);
      if (e.ownerSource == LegacyOwnerSource.device) {
        expect(
          targetFor(e, 'acct:x'),
          isNot(LegacyOutcome.mapped),
          reason: e.name,
        );
        expect(heldOwnerRef(e, 'acct:x'), '', reason: e.name);
      }
    }
  });

  test('device-wide personal values are held unclaimed', () {
    for (final n in [
      'streak.pausedRanges',
      'streak.pausedSince',
      'consent.records.v1',
      'gratitude_<day>_l<n>',
      'memory.sensitive.<category>',
    ]) {
      final e = lookupLegacyKind(LegacyStore.setting, n)!;
      expect(e.outcome, LegacyOutcome.protectedArea, reason: n);
      expect(e.ownerSource, LegacyOwnerSource.device, reason: n);
      expect(e.note, contains('unclaimed'), reason: n);
      expect(heldOwnerRef(e, 'acct:x'), '', reason: n);
    }
    // The old top-level profile of app_meta (no setting key of its own).
    final p = lookupLegacyKind(LegacyStore.box, 'app_meta#userProfile')!;
    expect(p.ownerSource, LegacyOwnerSource.device);
    expect(p.note, contains('unclaimed'));
  });

  test('the decisions of the roadmap hold (section 5.1)', () {
    LegacyKindEntry at(LegacyStore s, String n) => lookupLegacyKind(s, n)!;
    // A subscription is a plan, never a movement.
    expect(at(LegacyStore.drift, 'Subscriptions').kind, isNot(kKindMovement));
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
    // Brain cells: the families decide; edges carry no owner stamp.
    expect(at(LegacyStore.drift, 'Cells').outcome, LegacyOutcome.split);
    expect(at(LegacyStore.drift, 'Edges').note, contains('no owner stamp'));
  });

  test('key material and tokens are exempt, never copied or exported', () {
    for (final n in [
      'lifeos_hive_encryption_key',
      'lifeos_db_active_key_id',
      'lifeos_db_key_<id>',
      'lifeos.provider_credential.v1.<suffix>',
      'lifeos.sync_recovery.device_key.v1.<binding>',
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
      lookupLegacyKind(LegacyStore.drift, 'FinanceTransactions')?.outcome,
      LegacyOutcome.protectedArea,
    );
    expect(
      lookupLegacyKind(LegacyStore.drift, 'WriteJournals')?.outcome,
      LegacyOutcome.exempt,
    );
    expect(lookupLegacyKind(LegacyStore.hive, 'YokBoyleTip'), isNull);
  });
}
