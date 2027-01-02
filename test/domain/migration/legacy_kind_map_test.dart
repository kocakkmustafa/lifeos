import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

// L2-037 · inventory of the old store → new store map. The source tree is
// read only: every @HiveType, Drift table class, brain CellFamily, Hive box
// and settings key must have exactly one entry, no entry may name something
// that is not there any more, and removing any single entry turns it red.

// Annotation arguments may span lines; the class may be sealed, base,
// interface, abstract or final, with further annotations in between.
final _hiveRe = RegExp(
  r'@HiveType\((?:[^()]|\([^()]*\))*\)[\s\S]*?^[ \t]*'
  r'(?:(?:abstract|final|sealed|base|interface)\s+)*(?:class|enum)\s+(\w+)',
  multiLine: true,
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
  'app/di/legacy_copy_runtime.dart:name':
      'L2-045 copy: loop over the boxes the map names; isBoxOpen, then box '
      'with each value type a box is opened with; boxExists finds a closed '
      'one, read once with the export\'s read-only open; isBoxOpen again '
      'after the read (an encrypted one stays open and is read live)',
  "app/di/legacy_copy_runtime.dart:'\${name}__enc'":
      'L2-045 copy: boxExists of the encrypted twin of a box the map names',
  'app/di/legacy_hold_erasure_binding.dart:name':
      'L2-045 erasure in the copy: the box a held source ref names; isBoxOpen, '
      'then box with each plain value type; opens none',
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
  "features/finance/data/finance_owner_purge.dart:'\${name}__enc'":
      'L2-225: boxExists of the encrypted twin <name>__enc of a scanned box',
  'core/storage/one_per_person_boxes.dart:name':
      'L2-225: loop over its own three constants, each scanned where it is '
      'opened; isBoxOpen and boxExists ask whether one stayed closed, nothing '
      'is read or written here',
  "core/storage/one_per_person_boxes.dart:'\${name}__enc'":
      'L2-225: boxExists of the encrypted twin <name>__enc of a scanned box',
  'core/services/owner_traces.dart:name':
      'L2-225: loop over registered box names; isBoxOpen, then only the keys '
      'are read, through the owned boxes',
  "core/services/owner_traces.dart:'\${box}__enc'":
      'L2-225: boxExists of the encrypted twin of the day records box',
  'data/repositories/hive_data_executor.dart:n':
      'loop over registered box names; each is scanned at its declaration',
  'data/repositories/hive_data_executor.dart:name':
      'loop over registered box names; each is scanned at its declaration',
  'data/repositories/write/health_entry_writes.dart:n':
      'generic opener; its callers name the box',
};

// Settings keys: preferences, the secure settings box and secure storage.
// Group 1 = literal key, group 2 = identifier.
// The receivers of a preference call: the names a file declares as
// SharedPreferences (type, `= await SharedPreferences.getInstance()`), the
// usual names, or the inline instance.
const List<String> _prefsNamesDefault = [
  'prefs',
  '_prefs',
  'preferences',
  'sp',
  'p',
  'instance',
];
final _prefsDecl = RegExp(
  r'\bSharedPreferences\??\s+(\w+)\s*[;=,)]|'
  r'\b(\w+)\s*=\s*(?:await\s+)?SharedPreferences\.getInstance\(\)',
);
Set<String> _prefsNames(String text) => {
  ..._prefsNamesDefault,
  for (final m in _prefsDecl.allMatches(text)) (m.group(1) ?? m.group(2))!,
};
String _prefsTarget(Set<String> names) =>
    '(?:\\b(?:${names.map(RegExp.escape).join('|')})\\s*[!?]?|'
    r"\(await\s+SharedPreferences\.getInstance\(\)\))\s*\.\s*";
const String _prefsMethods =
    r'(?:(?:get|set)(?:String|Bool|Int|Double|StringList)?|remove|containsKey)';
final _secureStorageCall = RegExp(
  r"\.(?:read|write|delete)\(\s*key:\s*(?:'([^']+)'|([A-Za-z_][\w.]*))",
);
List<RegExp> _prefsCalls(_Src f) => [
  RegExp(
    '${_prefsTarget(_prefsNames(f.text))}$_prefsMethods'
    r"\(\s*(?:'([^']+)'|([A-Za-z_][\w.]*))",
  ),
  _secureStorageCall,
];

/// Receivers of get/set/remove/containsKey in files that use preferences
/// that are not preferences, each with what it is. A new receiver there
/// fails the test until it is a declared preference name or listed here.
const Map<String, String> _notPrefsReceivers = {
  'app/di/story_brain_binding.dart:box': 'Hive box',
  'features/brain/story_day_cells.dart:had': 'a map of entry shares',
  'application/story/kinds/person_story_port.dart:_tails':
      'a map of queue tails',
  'core/privacy/pending_withdrawal.dart:_events': 'a map of events',
  'core/services/memory_facts_service.dart:_unconfirmedDeletes': 'a map',
  'core/services/memory_category_preferences.dart:current': 'a set',
  'features/chat/chat_page.dart:_writes': 'a set of pending writes',
  'features/chat/chat_page.dart:data': 'the fields of a chat action',
  'features/chat/chat_page.dart:_retriedNotes': 'a set of note ids',
  'features/chat/chat_page.dart:_writingNotes': 'a set of note ids',
  'features/brain/presentation/brain_insights_screen.dart:data': 'a map',
  'core/storage/leftover_source.dart:wanted': 'a set',
  'core/services/memory_facts_service.dart:box': 'Hive box',
  'app/di/legacy_copy_runtime.dart:box':
      'Hive box of the L2-045 copy, read whole after the export\'s '
      'read-only open',
};

/// Receivers of preference-like calls that are neither preference names
/// nor listed in [_notPrefsReceivers].
Set<String> _unknownPrefsReceivers() => {
  for (final f in _files)
    if (f.text.contains('package:shared_preferences/'))
      for (final m in RegExp(
        '\\b([A-Za-z_]\\w*)\\s*[!?]?\\s*\\.\\s*$_prefsMethods\\(',
      ).allMatches(f.text))
        if (!_prefsNames(f.text).contains(m.group(1)) &&
            !_notPrefsReceivers.containsKey('${f.path}:${m.group(1)}'))
          '${f.path}:${m.group(1)}',
};
final _secureSettingCall = RegExp(
  r"(?:readSecureSetting|writeSecureSetting|deleteSecureSetting)\(\s*"
  r"(?:'([^']+)'|([A-Za-z_][\w.]*))",
);

/// Keys built at run time (`file:identifier` or `file:'literal'`), each with
/// the entry name that covers it. A new unresolved call fails the test until
/// it is resolved or named here.
const Map<String, String> _dynamicKeys = {
  'core/crypto/sync_key_service.dart:_activeVersionKey':
      'lifeos_sync_key_active_version_<account>',
  'core/crypto/sync_key_service.dart:_keyStorageKey':
      'lifeos_sync_key_v<n>_<account>',
  // L2-123: the root key items of one account (held, pending, confirmed check),
  // read and written through a local name; secrets of the owner like the
  // other sync key items above.
  'core/crypto/sync_key_service.dart:name': 'lifeos_sync_key_v<n>_<account>',
  'core/crypto/sync_key_service.dart:_pendingStorageKey':
      'lifeos_sync_key_pending_v<n>_<account>',
  'core/crypto/sync_key_service.dart:_confirmedStorageKey':
      'lifeos_sync_key_confirmed_v<n>_<account>',
  // L2-124: the marks of the recovery code (written, owed).
  'core/crypto/sync_key_service.dart:_recoveryMarkKey':
      'lifeos_recovery_<mark>_<account>',
  // L2-124: the keys set aside after a root conflict, never deleted.
  'core/crypto/sync_key_service.dart:_asideStorageKey':
      'lifeos_sync_key_aside_<account>',
  'core/transfer/transfer_keys.dart:name': 'lifeos_db_key_<id>',
  'data/sources/secure_source_row_keys.dart:name':
      'lifeos_source_row_key.<owner>',
  // L2-056: reads the drafts of each scope for the photo names they hold.
  'core/storage/kept_chat_photos.dart:key': 'chat_raw_drafts_v1',
  'core/storage/gratitude_journal_store.dart:key': 'gratitude_<day>_l<n>',
  // L2-225: the place an owner mark names, read only behind the same prefix.
  'core/storage/gratitude_journal_store.dart:place': 'gratitude_<day>_l<n>',
  'core/services/memory_category_preferences.dart:key':
      'memory.sensitive.<category>',
  'core/services/river_sensitive_choice.dart:name': 'nehir.sensitive::<scope>',
  'core/search/search_document.dart:MemoryCategoryPreferences.key':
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
  'core/services/notice_store.dart:\'\$_donePrefix\$id.\${pressed.millisecondsSinceEpoch}\'':
      'notice.done.<press>',
  'core/services/notice_store.dart:key': 'notice.done.<press>',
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
  'core/services/guest_only_proof.dart:key':
      'L2-225: reads recordsKey, unreadableKey, syncedKey of the consent '
      'store; names no key',
  'app/di/legacy_copy_runtime.dart:k':
      'L2-045 copy reads each preference key getKeys() lists; names no key',
  'data/sources/personal_words_search_source.dart:key':
      'L2-093 r7 search reads the gratitude_<day>_l<n> keys getKeys() lists '
      '(placed on their own line); names no key',
};

/// How often each dynamic argument ([_dynamicBoxes], [_dynamicKeys],
/// [_passThrough]) occurs: a new call with the same argument in the same
/// file fails the test until its count and reason are checked here.
const Map<String, int> _unresolvedCounts = {
  'core/security/encrypted_box_opener.dart:name': 11,
  'core/security/encrypted_box_opener.dart:\'\${name}__enc\'': 3,
  'core/security/encrypted_box_opener.dart:stagingName': 1,
  'core/transfer/transfer_restore_service.dart:name': 1,
  'app/di/legacy_copy_runtime.dart:name': 7,
  'app/di/legacy_copy_runtime.dart:k': 1,
  'app/di/legacy_hold_erasure_binding.dart:name': 4,
  "app/di/legacy_copy_runtime.dart:'\${name}__enc'": 1,
  'core/storage/hive_service.dart:String': 5,
  'core/storage/hive_service.dart:name': 6,
  'core/storage/hive_service.dart:entry.value': 1,
  'core/storage/hive_service.dart:boxName': 5,
  'core/storage/personal_boxes.dart:name': 5,
  'core/storage/owned_record_stores.dart:name': 1,
  'core/storage/owned_box.dart:this.name': 1,
  'core/storage/owned_box.dart:name': 5,
  'core/storage/owned_box.dart:\'\${name}__enc\'': 1,
  'core/storage/owned_view.dart:_store.name': 1,
  'core/storage/owned_boxes.dart:name': 2,
  'core/storage/legacy_plain_migration.dart:name': 5,
  'core/storage/legacy_plain_migration.dart:\'\${name}__enc\'': 1,
  'core/export/full_export_service.dart:name': 5,
  'core/export/full_export_service.dart:ad': 3,
  'core/services/account_deletion_service.dart:name': 2,
  'core/services/account_deletion_service.dart:\'\${name}__enc\'': 1,
  'data/repositories/write/health_entry_writes.dart:n': 2,
  'features/finance/data/finance_owner_purge.dart:name': 8,
  "features/finance/data/finance_owner_purge.dart:'\${name}__enc'": 1,
  'core/storage/one_per_person_boxes.dart:name': 2,
  "core/storage/one_per_person_boxes.dart:'\${name}__enc'": 1,
  'core/services/owner_traces.dart:name': 1,
  "core/services/owner_traces.dart:'\${box}__enc'": 1,
  'data/repositories/hive_data_executor.dart:n': 2,
  'data/repositories/hive_data_executor.dart:name': 1,
  'data/sources/secure_source_row_keys.dart:name': 2,
  'data/sources/personal_words_search_source.dart:key': 1,
  'core/database/encryption_key_manager.dart:\'\$_keyPrefix\$activeId\'': 2,
  'core/database/encryption_key_manager.dart:\'\$_keyPrefix\$version\'': 1,
  'core/database/encryption_key_manager.dart:\'\$_keyPrefix\$nextId\'': 1,
  'core/database/encryption_key_manager.dart:key': 1,
  'core/crypto/sync_device_key_service.dart:key': 3,
  // L2-124: promote, keepOlderKey, the delete after a new root, the set
  // aside and the read lookup read and write the same names of this device's
  // sync keys; the one new name is the item of the keys set aside.
  'core/crypto/sync_key_service.dart:_activeVersionKey': 10,
  'core/crypto/sync_key_service.dart:_keyStorageKey': 5,
  'core/crypto/sync_key_service.dart:name': 20,
  'core/crypto/sync_key_service.dart:_pendingStorageKey': 3,
  'core/crypto/sync_key_service.dart:_confirmedStorageKey': 3,
  'core/crypto/sync_key_service.dart:_recoveryMarkKey': 3,
  'core/crypto/sync_key_service.dart:_asideStorageKey': 2,
  'core/transfer/transfer_keys.dart:name': 3,
  // L2-225: one more delete and its read-back, of names the map knows.
  'core/storage/private_preferences_erasure.dart:key': 3,
  'core/storage/gratitude_journal_store.dart:key': 6,
  'core/storage/gratitude_journal_store.dart:place': 1,
  'core/integrity/failure_journal.dart:key': 8,
  'core/services/memory_category_preferences.dart:key': 3,
  'core/services/river_sensitive_choice.dart:name': 3,
  'core/services/notice_store.dart:\'\$_donePrefix\$id.\${pressed.millisecondsSinceEpoch}\'':
      1,
  // L2-104: read and dropped one by one; the loop of the full erasure.
  'core/services/notice_store.dart:key': 3,
  'core/search/search_document.dart:MemoryCategoryPreferences.key': 1,
  'core/services/provider_credential_store.dart:key': 3,
  'features/settings/domain/mcp_connect_service.dart:_key': 3,
  'core/privacy/consent_store.dart:key': 2,
  'core/services/guest_only_proof.dart:key': 1,
  'core/storage/kept_chat_photos.dart:key': 1,
  'core/storage/hive_service.dart:key': 1,
};

/// Keys reached through an injected reader (no scanned call), each with the
/// file that holds its constant.
const Map<String, String> _indirectKeys = {
  'chat_pending_notes_v1': 'lib/core/storage/hive_service.dart',
};

/// Old settings keys the code still names (it reads, restores or erases
/// them) though no current writer is scanned: concrete key → file that holds
/// its literal. Each must reach a named entry, never a catch-all.
const Map<String, String> _oldNamedKeys = {
  'on_device_llm_opt_in': 'core/transfer/transfer_restore_service.dart',
  'user.persona': 'core/storage/private_preferences_erasure.dart',
  'user.persona.dashboards': 'core/transfer/transfer_restore_service.dart',
  'user.persona.selectedAt': 'core/transfer/transfer_restore_service.dart',
  'supabase.auth.token-code-verifier':
      'core/storage/private_preferences_erasure.dart',
};

/// Entries of [_oldNamedKeys], of the restore lists of the secure settings
/// box, and the catch-alls: all are settings entries of the inventory.
Set<String> _oldKeyEntries() => {
  for (final k in {
    ..._oldNamedKeys.keys,
    ...HiveBoxTransferValidator.secureSettingsUserKeys,
    ...HiveBoxTransferValidator.secureSettingsSystemKeys,
    'sb-abc-auth-token',
  })
    legacySettingEntry(LegacySettingsArea.secureSettings, k).name,
  ...kLegacySettingsCatchAll.values,
  kLegacySecretLikeKey,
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

typedef _Scan = ({
  Set<String> found,
  Set<String> unresolved,
  Map<String, int> counts,
});

/// Names found by the calls of each file; unresolved arguments as
/// `file:argument`, with how often each occurs.
_Scan _scanCalls(Iterable<RegExp> Function(_Src f) callsOf) {
  final found = <String>{};
  final unresolved = <String>{};
  final counts = <String, int>{};
  for (final f in _files) {
    for (final re in callsOf(f)) {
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
          counts.update('${f.path}:$id', (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
  }
  return (found: found, unresolved: unresolved, counts: counts);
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
  final boxes = _scanCalls((_) => [_boxCalls]);
  final unknownBoxes = boxes.unresolved.difference(_dynamicBoxes.keys.toSet());
  expect(unknownBoxes, isEmpty, reason: 'box argument without a name');
  final declared = {
    for (final f in _files)
      for (final m in _boxDeclared.allMatches(f.text))
        if (_notBoxDeclared[m.group(1)] != f.path) m.group(1)!,
  };
  final prefs = _scanCalls(_prefsCalls);
  final secure = _scanCalls((_) => [_secureSettingCall]);
  expect(_unknownPrefsReceivers(), isEmpty, reason: 'preference receiver');
  final counts = {...boxes.counts};
  for (final c in [prefs.counts, secure.counts]) {
    c.forEach((k, n) => counts.update(k, (o) => o + n, ifAbsent: () => n));
  }
  expect(counts, _unresolvedCounts, reason: 'dynamic argument count');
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
    boxes: {...declared, ...boxes.found, ..._boxCollections()},
    settings: {
      ...PersonalMetaBox.keys,
      ...prefs.found,
      ...secure.found,
      ..._dynamicKeys.values,
      ..._indirectKeys.keys,
      ..._directSecureKeys(),
      ..._oldKeyEntries(),
    },
    secureSettings: {
      ...secure.found,
      ..._indirectKeys.keys,
      ..._directSecureKeys(),
      for (final k in HiveBoxTransferValidator.secureSettingsUserKeys)
        legacySettingEntry(LegacySettingsArea.secureSettings, k).name,
      kLegacySettingsCatchAll[LegacySettingsArea.secureSettings]!,
    },
  );
}

// ---- Files that name the secure settings box ----

/// Every file that names the `secure_settings` box, with what it does there.
/// A file that writes keys with `box.put` names the entry of its key family;
/// a new file that names the box fails the test until it is listed.
const Map<String, String> _secureSettingsFiles = {
  'core/storage/hive_service.dart':
      'wrapper: read/write/deleteSecureSetting, callers scanned',
  'core/storage/capture_erase_intents.dart': 'capture_erase_v1::<scope>::<id>',
  'core/transfer/transfer_restore_service.dart': 'names the box, writes no key',
  'core/export/full_export_service.dart': 'names the box, writes no key',
  'data/repositories/legacy_copy_sources.dart':
      'L2-045 copy: names the box to pick the settings area, writes no key',
  'domain/migration/legacy_copy_plan.dart':
      'L2-045 claim: names the box to pick the settings area, writes no key',
};

/// Key families written with `box.put` straight into `secure_settings`.
Set<String> _directSecureKeys() => {
  for (final v in _secureSettingsFiles.values)
    if (v.contains('<scope>')) v,
};

// ---- Box name collections (`const … boxNames = {…}`) ----

/// Const collections named like box lists that hold no Hive box names.
/// Declared names that are not Hive boxes, each with the one file that may
/// declare it: the journal list is a logical store of the gate's tracker
/// executor; its data lives under the main box key `lifeos#journal_entries`.
const Map<String, String> _notBoxDeclared = {
  'journal': 'data/repositories/tracker_hive_executor.dart',
};

const Map<String, String> _notBoxCollections = {
  'trackerBoxes': 'logical gate stores of TrackerHiveExecutor, not Hive boxes',
};

final _boxCollection = RegExp(
  r'(?:const|final)\s+(?:(?:Set|List|Map|Iterable)<[^>]*>\s+)?'
  r'(\w*[Bb]ox(?:es|Names?)\w*)\s*=\s*'
  r'(?:const\s*)?(?:<[^>]*>\s*)?[{\[]([^}\]]*)[}\]]',
);

/// Literal box names in const box collections (map: the values).
Set<String> _boxCollections() => {
  for (final f in _files)
    for (final m in _boxCollection.allMatches(f.text))
      if (!_notBoxCollections.containsKey(m.group(1)))
        for (final l in RegExp(
          r"(?:^|[,{\[\s]|:\s*)'([a-z0-9_]+)'(?!\s*:)",
        ).allMatches(m.group(2)!.replaceAll(RegExp(r'//[^\n]*'), '')))
          l.group(1)!,
};

// ---- app_meta keys written by the code ----

/// Text inside the brackets that open at [open].
String _argAt(String text, int open) {
  var depth = 0;
  for (var i = open; i < text.length; i++) {
    final c = text[i];
    if (c == '(' || c == '{' || c == '[') depth++;
    if (c == ')' || c == '}' || c == ']') {
      depth--;
      if (depth == 0) return text.substring(open + 1, i);
    }
  }
  return '';
}

/// Keys (literal or identifier) of the map literal at depth 1 of [arg].
List<String> _mapKeys(String arg) {
  final out = <String>[];
  final key = RegExp(r"""^(?:'([^'$]+)'|([A-Za-z_][\w.]*))\s*:(?!:)""");
  var depth = 0;
  for (var i = 0; i < arg.length; i++) {
    final c = arg[i];
    if (c == '{' || c == '[' || c == '(') {
      depth++;
    } else if (c == '}' || c == ']' || c == ')') {
      depth--;
    } else if (depth == 1) {
      final before = arg.substring(0, i).trimRight();
      if (!before.endsWith('{') && !before.endsWith(',')) continue;
      if (i > 0 && RegExp(r'[\w.]').hasMatch(arg[i - 1])) continue;
      final m = key.firstMatch(arg.substring(i));
      if (m != null) {
        out.add(m.group(1) != null ? "'${m.group(1)}'" : m.group(2)!);
      }
    }
  }
  return out;
}

const _topWriters = ['writeAppMeta(', 'writeMeta('];
const _sliceWriters = ['updateScopedMeta(', 'writeScopedMeta('];

/// Identifiers used as app_meta keys that are not constants, with the key
/// they stand for. A new one fails the test until it is resolved or listed.
const Map<String, List<String>> _metaKeyParams = {
  'core/storage/legacy_scope_claim.dart:metaKey': [
    'brainLegacyClaim',
    'memoryLegacyClaim',
  ],
};

typedef _MetaWrites = ({
  Set<String> top,
  Set<String> slice,
  Set<String> unresolved,
});

_MetaWrites _metaWrites() {
  final top = <String>{};
  final slice = <String>{};
  final unresolved = <String>{};
  void add(Set<String> into, String path, String raw) {
    if (raw.startsWith("'")) {
      into.add(raw.substring(1, raw.length - 1));
      return;
    }
    final hit = _consts.resolve(path, raw);
    final listed = _metaKeyParams['$path:$raw'];
    if (hit != null) {
      into.add(hit);
    } else if (listed != null) {
      into.addAll(listed);
    } else {
      unresolved.add('$path:$raw');
    }
  }

  for (final f in _files) {
    if (f.path == 'domain/migration/legacy_kind_map.dart') continue;
    var writes = false;
    for (final (calls, into) in [(_topWriters, top), (_sliceWriters, slice)]) {
      for (final call in calls) {
        for (
          var i = f.text.indexOf(call);
          i >= 0;
          i = f.text.indexOf(call, i + 1)
        ) {
          if (i > 0 && RegExp(r'\w').hasMatch(f.text[i - 1])) continue;
          writes = true;
          final arg = _argAt(f.text, i + call.length - 1);
          final open = arg.indexOf('{');
          if (open < 0 || arg.substring(0, open).trim().isNotEmpty) continue;
          for (final k in _mapKeys(arg.substring(open))) {
            add(into, f.path, k);
          }
        }
      }
    }
    if (!writes) continue;
    // `meta['x'] = …` / `cleaned['x'] = …` before a whole-map write.
    for (final m in RegExp(
      r"""\b(?:meta|cleaned)\[\s*('[^'$]+'|[A-Za-z_][\w.]*)\s*\]\s*=(?!=)""",
    ).allMatches(f.text)) {
      add(top, f.path, m.group(1)!);
    }
  }
  return (top: top, slice: slice, unresolved: unresolved);
}

/// Problems of a part key table [keys] against the code: a key written by the
/// code that no part of its level names, a key named twice in one level, a
/// named key that is not in the code.
List<String> _metaProblems(Map<String, List<String>> keys, _MetaWrites w) {
  final out = <String>[];
  final split = lookupLegacyKind(LegacyStore.box, 'app_meta')!;
  final top = <String>[];
  final slice = <String>[];
  for (final p in split.parts) {
    final ks = keys[p];
    if (ks == null || ks.isEmpty) {
      out.add('part $p names no key');
      continue;
    }
    (p.startsWith('app_meta#scopes.') ? slice : top).addAll(ks);
  }
  for (final (what, list, written) in [
    ('top-level', top, w.top),
    ('slice', slice, w.slice),
  ]) {
    final dup = list.where((k) => list.where((x) => x == k).length > 1);
    if (dup.isNotEmpty) out.add('$what key in two parts: ${dup.toSet()}');
    // The slice container is read slice by slice, not as a part.
    final missing = written.difference({...list, kLegacySliceContainer});
    if (missing.isNotEmpty) out.add('$what key without part: $missing');
    if (!list.contains(kLegacyOtherKeys)) out.add('$what without catch-all');
  }
  final literals = {
    for (final f in _files)
      if (f.path != 'domain/migration/legacy_kind_map.dart')
        for (final m in RegExp(r"'([A-Za-z_][\w.]*)'").allMatches(f.text))
          m.group(1)!,
    ..._consts.qualified.values,
  };
  for (final k in {...top, ...slice}) {
    if (k != kLegacyOtherKeys && !literals.contains(k)) {
      out.add('key $k is not in the code');
    }
  }
  return out;
}

// ---- Key families of one box bound to the code ----

/// Key families of `health_v2_cache` (HealthRecordsStore) built by the code.
/// `_rangeKey('x')` and the helpers taking a `String prefix` → `x_list`,
/// `_key('x', date)` → `x_<y>_<m>_<d>`, `'${_rangeKey('bio')}_$m'` →
/// `bio_list_<metric>`, constants passed to `store.get/put(scope, key)`.
({Set<String> found, Set<String> unresolved}) _healthFamilies() {
  final found = <String>{};
  final unresolved = <String>{};
  for (final f in _files) {
    if (!f.text.contains('HealthRecordsStore')) continue;
    if (f.path.startsWith('core/')) continue; // the store and its registry
    final prefixFns = {
      for (final m in RegExp(
        r'\b(_\w+)(?:<\w+>)?\(\s*String prefix',
      ).allMatches(f.text))
        m.group(1)!,
    };
    for (final fn in prefixFns) {
      for (final m in RegExp(
        '\\b$fn(?:<\\w+>)?\\(\\s*\'(\\w+)\'',
      ).allMatches(f.text)) {
        final p = m.group(1)!;
        if (fn == '_key') {
          found.add('${p}_<y>_<m>_<d>');
        } else if (f.text.substring(m.end).startsWith(')}_')) {
          found.add('${p}_list_<metric>');
        } else {
          found.add('${p}_list');
        }
      }
    }
    for (final m in RegExp(
      r'(?:HealthRecordsStore\.store|_store)\.(?:get|put|delete)\(\s*\w+,\s*([A-Za-z_]\w*)',
    ).allMatches(f.text)) {
      final id = m.group(1)!;
      final hit = _consts.resolve(f.path, id);
      if (hit != null) {
        found.add(hit);
      } else if (!_healthLocalKeys.contains('${f.path}:$id')) {
        unresolved.add('${f.path}:$id');
      }
    }
  }
  return (found: found, unresolved: unresolved);
}

/// Local key variables built from `_key`/`_rangeKey` of the same file (whose
/// calls are scanned above). A new one fails the test until it is listed.
const Set<String> _healthLocalKeys = {
  'features/health/data/repositories/health_repository_v2.dart:key',
  'features/health/repositories/health_repository.dart:key',
};

/// Keys of the main `lifeos` box: `readBox/writeBox(key)` of HiveService.
/// `JournalStore.key(scope)` and `PeopleStore.keyOf(scope)` stand for the
/// journal and the people families.
Set<String> _lifeosFamilies() {
  final out = <String>{};
  for (final f in _files) {
    for (final m in RegExp(
      r"\b(?:readBox|writeBox)\(\s*(?:'([^']+)'|([A-Za-z_][\w.]*))",
    ).allMatches(f.text)) {
      final id = m.group(2);
      if (m.group(1) != null) {
        out.add(m.group(1)!);
      } else if (id == 'String') {
        continue; // the declaration
      } else if (id == 'JournalStore.key') {
        out.add(_consts.resolve(f.path, 'JournalStore.baseKey')!);
      } else {
        out.add(_consts.resolve(f.path, id!) ?? '?$id');
      }
    }
    // L2-083: a file that opens the main box itself (`boxName = 'lifeos'`,
    // `PeopleCardKeys.boxName`, `Hive.box(...'lifeos')`) and reads or writes
    // it by a literal, a key constant or `keyOf(scope)`.
    if (!f.text.contains("boxName = 'lifeos'") &&
        !f.text.contains('PeopleCardKeys.boxName') &&
        !RegExp(r"Hive\.box<[^>]*>\(\s*'lifeos'").hasMatch(f.text)) {
      continue;
    }
    for (final m in RegExp(
      r"(?:\bbox|\bHive\.box<[^>]*>\([^)]*\))\.(?:get|put|delete)\("
      r"\s*(?:'([^']+)'|([A-Za-z_]\w*))",
    ).allMatches(f.text)) {
      if (m.group(1) != null) {
        out.add(m.group(1)!);
        continue;
      }
      final id = m.group(2)!;
      // Locals that hold `keyOf(...)` or a key taken from a list of those.
      if (id == 'key' || id == 'from') continue;
      out.add(
        _consts.resolve(f.path, id == 'keyOf' ? 'legacyKey' : id) ?? '?$id',
      );
    }
  }
  return out;
}

/// Families a box split names (the part names after `#`, `*` = other).
Set<String> _partFamilies(String box) => {
  for (final p in lookupLegacyKind(LegacyStore.box, box)!.parts)
    ...legacyPartKeys(p),
};

// ---- Owner sources against OwnedRows ----

String _snake(String pascal) => pascal
    .replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => '_${m.group(1)}')
    .toLowerCase();

/// Body of the Drift table class [name].
String? _tableBody(String name) {
  for (final f in _files) {
    final m = RegExp(
      '^class\\s+$name\\s+extends\\s+Table\\s*\\{',
      multiLine: true,
    ).firstMatch(f.text);
    if (m != null) return _argAt(f.text, m.end - 1);
  }
  return null;
}

/// Problems of the Drift owner sources of [map] against OwnedRows and the
/// table columns.
List<String> _ownerProblems(List<LegacyKindEntry> map) {
  final out = <String>[];
  for (final e in map.where((e) => e.store == LegacyStore.drift)) {
    final table = _snake(e.name);
    final body = _tableBody(e.name) ?? '';
    final hasOwner = RegExp(r'\bget\s+ownerRef\b').hasMatch(body);
    final child = OwnedRows.children[table];
    final src = e.ownerSource;
    if (child != null) {
      if (src != LegacyOwnerSource.parentRow || e.parent == null) {
        out.add('${e.name}: child of ${child.parent} must name parentRow');
      } else if (_snake(e.parent!) != child.parent) {
        out.add('${e.name}: parent ${e.parent} is not ${child.parent}');
      }
    } else if (OwnedRows.archive.contains(table)) {
      if (src != LegacyOwnerSource.device) {
        out.add('${e.name}: archive table must be device');
      }
    } else if (OwnedRows.roots.containsKey(table) || hasOwner) {
      if (src != LegacyOwnerSource.ownerColumn) {
        out.add('${e.name}: table with owner_ref must be ownerColumn');
      }
    } else if (src == LegacyOwnerSource.ownerColumn) {
      out.add('${e.name}: ownerColumn without an owner_ref column');
    } else if (src == LegacyOwnerSource.parentRow) {
      if (e.parent == null || _tableBody(e.parent!) == null) {
        out.add('${e.name}: parentRow names no Drift parent');
      }
    }
    if (src == LegacyOwnerSource.ownerColumn && !hasOwner) {
      out.add('${e.name}: ownerColumn but the class has no ownerRef');
    }
  }
  return out;
}

// ---- Old fields of a mapped entry ----

/// `Table` overrides of Drift that are getters but no columns (L2-047 6.1.1).
const _driftNonColumns = {
  'primaryKey',
  'tableName',
  'uniqueKeys',
  'customConstraints',
  'withoutRowId',
  'isStrict',
  'dontWriteConstraints',
};

/// Column names of a Drift table class body (`get name =>`).
Set<String> _driftFieldsOf(String body) => {
  for (final m in RegExp(r'\bget\s+(\w+)\s*=>').allMatches(body))
    if (!_driftNonColumns.contains(m.group(1))) m.group(1)!,
};

/// `@HiveField` names of the class [name] that carries `@HiveType(` in
/// [files]; a plain class of the same name elsewhere is never read
/// (L2-047 6.1.1). Null when none is found or a field cannot be read.
Set<String>? _hiveFieldsIn(List<_Src> files, String name) {
  for (final f in files) {
    for (final m in _hiveRe.allMatches(f.text)) {
      if (m.group(1) != name) continue;
      final open = f.text.indexOf('{', m.end);
      if (open < 0) return null;
      final body = _argAt(f.text, open);
      final fields = [
        for (final h in RegExp(
          r'@HiveField\([^)]*\)\s*(?:@\w+(?:\([^)]*\))?\s*)*'
          r'(?:(?:late|final|var)\s+)*(?:[\w<>?, ]+?\s+)?(\w+)\s*[;=]',
        ).allMatches(body))
          h.group(1)!,
      ];
      // Every @HiveField must be read; else no field list is known.
      if (fields.length != '@HiveField('.allMatches(body).length) return null;
      return fields.toSet();
    }
  }
  return null;
}

/// Old field names of a Hive type (`@HiveField … name;`) or Drift table
/// (`get name =>`); null for any other store (no field list can be read).
Set<String>? _sourceFields(LegacyKindEntry e) {
  if (e.store == LegacyStore.drift) {
    final body = _tableBody(e.name);
    return body == null ? null : _driftFieldsOf(body);
  }
  if (e.store != LegacyStore.hive) return null;
  return _hiveFieldsIn(_files, e.name);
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
/// [fields] = the old fields; default: read from the source ([_sourceFields]).
List<String> _lossOf(LegacyKindEntry e, {Set<String>? fields}) {
  final spec = e.kind == null ? null : lookupKind(e.kind!, e.kindVersion);
  if (spec == null) return ['unknown kind ${e.kind} v${e.kindVersion}'];
  final out = <String>[];
  if (e.carries.isEmpty) out.add('no field list');
  final old = fields ?? _sourceFields(e);
  if (old == null) {
    out.add('no scanned field list for ${e.store.name}/${e.name}');
  } else {
    final dropped = old.difference(e.carries.keys.toSet());
    if (dropped.isNotEmpty) out.add('old fields not carried: $dropped');
    final unknown = e.carries.keys.toSet().difference(old);
    if (unknown.isNotEmpty) {
      out.add('carries fields the source lacks: $unknown');
    }
  }
  final targets = {
    for (final f in spec.fields) f.name,
    ...kLegacyEnvelopeFields,
  };
  for (final MapEntry(:key, :value) in e.carries.entries) {
    if (!targets.contains(value)) out.add('$key → $value is not a field');
  }
  for (final MapEntry(:key, :value) in e.sets.entries) {
    final f = spec.field(key);
    if (f == null) out.add('sets $key, not a field');
    if (e.carries.containsValue(key)) out.add('$key both carried and set');
    if (key == 'assetClass' && !kAssetClasses.contains(value)) {
      out.add('assetClass $value not in the closed set');
    }
  }
  for (final f in spec.requiredFields) {
    if (!e.carries.containsValue(f.name) && !e.sets.containsKey(f.name)) {
      out.add('${f.name} not filled');
    }
  }
  // One old field → one target; two old fields never land in one target.
  final targets2 = e.carries.values.toList();
  if (targets2.toSet().length != targets2.length) {
    out.add('two old fields share one target');
  }
  return out;
}

/// Drift column type of each column getter of a table body.
Map<String, String> _driftColumnTypes(String body) => {
  for (final m in RegExp(r'\b(\w+Column)\s+get\s+(\w+)\s*=>').allMatches(body))
    m.group(2)!: m.group(1)!,
};

/// Reasons the old Drift column types of [e] do not fit their targets.
List<String> _typeMisfits(LegacyKindEntry e) {
  final spec = lookupKind(e.kind!, e.kindVersion)!;
  final types = _driftColumnTypes(_tableBody(e.name)!);
  const textEnvelope = {'id', 'ownerRef', 'localDay'};
  const timeEnvelope = {'recordedAt', 'deletedAt'};
  final out = <String>[];
  for (final MapEntry(key: old, value: target) in e.carries.entries) {
    final col = types[old];
    final f = spec.field(target);
    final ok = switch (col) {
      // Every carried old string is `text` (6.1.3), never a v1 `string`.
      'TextColumn' =>
        textEnvelope.contains(target) || f?.type == PayloadFieldType.text,
      'IntColumn' => f?.type == PayloadFieldType.integer,
      'RealColumn' => f?.type == PayloadFieldType.number,
      'BoolColumn' => f?.type == PayloadFieldType.boolean,
      // Unix seconds to epoch ms exactly (6.1.5); updatedAt is a payload int.
      'DateTimeColumn' =>
        timeEnvelope.contains(target) ||
            (target == 'updatedAt' && f?.type == PayloadFieldType.integer),
      _ => false,
    };
    if (!ok) out.add('$old ($col) → $target (${f?.type.name})');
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
          expect(lookupKind(e.kind!, e.kindVersion), isNotNull, reason: what);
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
    expect(_lossOf(lossy, fields: {'title', 'monthlyLimit'}), isNotEmpty);
    const empty = LegacyKindEntry.mapsTo(
      LegacyStore.drift,
      'Y',
      kKindIntent,
      carries: {},
    );
    expect(_lossOf(empty, fields: const {}), isNotEmpty);
    const whole = LegacyKindEntry.mapsTo(
      LegacyStore.drift,
      'Z',
      kKindIntent,
      carries: {'id': 'id', 'title': 'title', 'status': 'status'},
    );
    expect(_lossOf(whole, fields: {'id', 'title', 'status'}), isEmpty);
    expect(_lossOf(whole, fields: {'id', 'title', 'status', 'x'}), isNotEmpty);
  });

  test('intent-like targets and plans that drop fields are protected', () {
    for (final n in ['DietTargets', 'HydrationTargets', 'SleepTargets']) {
      expect(
        lookupLegacyKind(LegacyStore.drift, n)?.outcome,
        LegacyOutcome.protectedArea,
        reason: n,
      );
    }
    // L2-047: intent version 2 carries every field of these plans, so they
    // are mapped to it (version 1 still drops fields and is never named).
    for (final n in [
      'FinanceBudgets',
      'FinanceGoals',
      'Subscriptions',
      'AssetReminders',
      'LongTermGoals',
    ]) {
      final e = lookupLegacyKind(LegacyStore.drift, n)!;
      expect(e.outcome, LegacyOutcome.mapped, reason: n);
      expect((e.kind, e.kindVersion), (kKindIntent, 2), reason: n);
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
      'mcp.key.<tokenId>',
      'supabase.auth.token',
      'supabase.auth.token-code-verifier',
      'sb-<ref>-auth-token',
      'lifeos_sync_key_active_version_<account>',
      'lifeos_sync_key_v<n>_<account>',
    ]) {
      expect(
        lookupLegacyKind(LegacyStore.setting, n)?.outcome,
        LegacyOutcome.exempt,
        reason: n,
      );
    }
  });

  test('lookupLegacyKind finds a known entry, not an unknown one', () {
    // L2-047: movement version 2 carries the old money row.
    expect(
      lookupLegacyKind(LegacyStore.drift, 'FinanceTransactions')?.outcome,
      LegacyOutcome.mapped,
    );
    expect(
      lookupLegacyKind(LegacyStore.drift, 'DietTargets')?.outcome,
      LegacyOutcome.protectedArea,
    );
    expect(
      lookupLegacyKind(LegacyStore.drift, 'WriteJournals')?.outcome,
      LegacyOutcome.exempt,
    );
    expect(lookupLegacyKind(LegacyStore.hive, 'YokBoyleTip'), isNull);
  });

  group('round 2: parts bound to the code', () {
    late final _MetaWrites w;
    setUpAll(() => w = _metaWrites());

    test('every app_meta key the code writes has exactly one part', () {
      expect(w.unresolved, isEmpty, reason: 'app_meta key without a name');
      expect(w.top, containsAll(['crashReportingEnabled', 'schemaVersion']));
      expect(w.slice, containsAll(['uncategorizedCategoryId', 'entitlement']));
      expect(_metaProblems(kLegacyPartKeys, w), isEmpty);
      // Stale listed parameters fail too.
      for (final k in _metaKeyParams.keys) {
        final path = k.substring(0, k.indexOf(':'));
        final id = k.substring(k.indexOf(':') + 1);
        expect(
          _files.singleWhere((f) => f.path == path).text,
          contains('$id:'),
          reason: k,
        );
        expect(_consts.resolve(path, id), isNull, reason: '$k resolves');
        for (final v in _metaKeyParams[k]!) {
          expect(
            _files.any((f) => f.text.contains("'$v'") && f.path != path),
            isTrue,
            reason: v,
          );
        }
      }
    });

    test('removing any written app_meta key from its part fails', () {
      for (final MapEntry(:key, :value) in kLegacyPartKeys.entries) {
        for (final k in value) {
          final level = key.startsWith('app_meta#scopes.') ? w.slice : w.top;
          if (!level.contains(k) && k != kLegacyOtherKeys) continue;
          final less = {
            for (final e in kLegacyPartKeys.entries)
              e.key: e.key == key ? [...e.value.where((x) => x != k)] : e.value,
          };
          expect(_metaProblems(less, w), isNotEmpty, reason: '$key: $k');
        }
      }
      // A new key family written by the code without a part fails.
      final more = (
        top: {...w.top, 'brandNewFamily'},
        slice: w.slice,
        unresolved: w.unresolved,
      );
      expect(_metaProblems(kLegacyPartKeys, more), isNotEmpty);
    });

    test('old personal meta keys still in app_meta are held unclaimed', () {
      expect(
        kLegacyPartKeys['app_meta#personal_legacy']!.toSet(),
        PersonalMetaBox.keys,
      );
      final e = lookupLegacyKind(LegacyStore.box, 'app_meta#personal_legacy')!;
      expect(e.outcome, LegacyOutcome.protectedArea);
      expect(e.ownerSource, LegacyOwnerSource.device);
      expect(heldOwnerRef(e, 'acct:x'), '');
    });

    test('health_v2_cache parts are exactly the key families of the code', () {
      final h = _healthFamilies();
      expect(h.unresolved, isEmpty, reason: 'health key without a name');
      expect(h.found, contains('fitness_<y>_<m>_<d>'));
      expect(h.found, contains('bio_list_<metric>'));
      expect(h.found, contains('health_routines'));
      expect(_partFamilies('health_v2_cache'), {...h.found, kLegacyOtherKeys});
    });

    test('lifeos parts are exactly the keys of the code', () {
      final l = _lifeosFamilies();
      expect(l, {'journal_entries', 'people_cards_v1'});
      expect(_partFamilies('lifeos'), {...l, kLegacyOtherKeys});
    });

    test('every file that names secure_settings is known', () {
      final naming = {
        for (final f in _files)
          if (f.text.contains("'secure_settings'") &&
              f.path != 'domain/migration/legacy_kind_map.dart')
            f.path,
      };
      expect(naming, _secureSettingsFiles.keys.toSet());
      for (final MapEntry(:key, :value) in _secureSettingsFiles.entries) {
        if (!value.contains('<scope>')) continue;
        final base = value.substring(0, value.indexOf('::'));
        final text = _files.singleWhere((f) => f.path == key).text;
        expect(text, contains("'$base'"), reason: key);
        expect(text, contains('.put('), reason: key);
      }
      final ss = lookupLegacyKind(LegacyStore.box, 'secure_settings')!;
      expect(ss.parts, contains('capture_erase_v1::<scope>::<id>'));
    });

    test('box names in const box collections are in the inventory', () {
      final listed = _boxCollections();
      expect(listed, contains('app_health_logs'));
      expect(inv.boxes, containsAll(listed));
    });
  });

  group('round 2: owners', () {
    test('owner sources agree with OwnedRows and the owner columns', () {
      expect(_ownerProblems(kLegacyKindMap), isEmpty);
      // The check itself: a child without its parent, a root marked device.
      final wrong = [
        for (final e in kLegacyKindMap)
          if (e.name == 'RoutineLogs')
            const LegacyKindEntry.protectChild(
              LegacyStore.drift,
              'RoutineLogs',
              'r',
              parent: 'Courses',
            )
          else if (e.name == 'Routines')
            const LegacyKindEntry.protect(
              LegacyStore.drift,
              'Routines',
              'r',
              LegacyOwnerSource.device,
            )
          else
            e,
      ];
      expect(_ownerProblems(wrong).length, 2);
      // Every child of OwnedRows has an entry that names it.
      for (final MapEntry(:key, :value) in OwnedRows.children.entries) {
        final e = kLegacyKindMap.singleWhere(
          (e) => e.store == LegacyStore.drift && _snake(e.name) == key,
        );
        expect(_snake(e.parent!), value.parent, reason: key);
      }
    });

    test('each key form reads its owner; bare keys read none', () {
      LegacyOwnerSource at(LegacyStore s, String n) =>
          lookupLegacyKind(s, n)!.ownerSource;
      final chat = at(LegacyStore.setting, 'chat_pending_notes_v1');
      expect(chat, LegacyOwnerSource.scopeSuffix);
      expect(readOwnerRef(chat, 'chat_pending_notes_v1::u1'), 'acct:u1');
      expect(readOwnerRef(chat, 'chat_pending_notes_v1::guest'), 'guest');
      expect(readOwnerRef(chat, 'chat_pending_notes_v1'), '');
      final raw = at(LegacyStore.setting, 'chat_raw_drafts_v1');
      expect(readOwnerRef(raw, 'chat_raw_drafts_v1::u1'), 'acct:u1');
      expect(readOwnerRef(raw, 'chat_raw_drafts_v1::guest'), 'guest');
      // The old reading (scope first) would have named the base key.
      expect(
        readOwnerRef(LegacyOwnerSource.scopeKey, 'chat_pending_notes_v1::u1'),
        'acct:chat_pending_notes_v1',
      );
      for (final p in lookupLegacyKind(LegacyStore.box, 'app_meta')!.parts) {
        if (!p.startsWith('app_meta#scopes.')) continue;
        expect(at(LegacyStore.box, p), LegacyOwnerSource.sliceKey, reason: p);
      }
      expect(readOwnerRef(LegacyOwnerSource.sliceKey, 'u1'), 'acct:u1');
      expect(readOwnerRef(LegacyOwnerSource.sliceKey, 'a::b'), '');
      final erase = at(LegacyStore.setting, 'capture_erase_v1::<scope>::<id>');
      expect(erase, LegacyOwnerSource.scopeInfix);
      expect(readOwnerRef(erase, 'capture_erase_v1::u1::42'), 'acct:u1');
      expect(readOwnerRef(erase, 'capture_erase_v1::u1'), '');
      final hidden = at(LegacyStore.box, 'brain_hidden_insights');
      expect(hidden, LegacyOwnerSource.scopeKeyOrPipe);
      expect(readOwnerRef(hidden, 'smartq|u1|sleep|hours'), 'acct:u1');
      expect(readOwnerRef(hidden, 'u1::smartq|sleep|hours'), 'acct:u1');
      expect(readOwnerRef(hidden, 'smartq|sleep'), '');
      expect(
        readOwnerRef(LegacyOwnerSource.scopeKey, 'u1::x::aside'),
        'acct:u1',
      );
      expect(readOwnerRef(LegacyOwnerSource.scopeKey, 'bare'), '');
      expect(readOwnerRef(LegacyOwnerSource.device, 'u1::x'), '');
      expect(readOwnerRef(LegacyOwnerSource.ownerColumn, 'acct:u1'), 'acct:u1');
      expect(readOwnerRef(LegacyOwnerSource.ownerColumn, 'acct:'), '');
      // The key forms are the ones the code builds.
      String src(String p) => _files.singleWhere((f) => f.path == p).text;
      expect(
        src('core/storage/hive_service.dart'),
        contains(r"'$chatPendingNotesBaseKey::$scope'"),
      );
      expect(
        src('core/storage/capture_erase_intents.dart'),
        contains(r"'$_base::$scope::'"),
      );
      expect(
        src('core/storage/owned_record_stores.dart'),
        contains("questionPrefix = 'smartq|'"),
      );
    });

    test('only what FinanceOwnerRefs.forScope writes counts as claimed', () {
      for (final s in ['guest', 'u1', '3f2a9c1e-0b7d-4e55-9a41-2c6d8e0f1a2b']) {
        expect(ownerRefForScope(s), FinanceOwnerRefs.forScope(s), reason: s);
        expect(isClaimedOwnerRef(FinanceOwnerRefs.forScope(s)), isTrue);
      }
      for (final r in [
        '',
        'acct:',
        'acct: ',
        'acct:a::b',
        'acct:guest',
        'acct:a|b',
        'acct:-a',
        ' guest',
        'guest::x',
        'ACCT:u1',
        'u1',
      ]) {
        expect(isClaimedOwnerRef(r), isFalse, reason: "'$r'");
      }
    });

    test('a mapped entry read with no owner is held unclaimed', () {
      const mapped = LegacyKindEntry.mapsTo(
        LegacyStore.box,
        'm',
        kKindIntent,
        carries: {'title': 'title', 'status': 'status'},
      );
      expect(heldOwnerRef(mapped, ''), '');
      expect(heldOwnerRef(mapped, 'acct:'), '');
      expect(heldOwnerRef(mapped, 'acct: '), '');
      expect(heldOwnerRef(mapped, 'acct:guest'), '');
      expect(targetFor(mapped, 'acct:a::b'), LegacyOutcome.protectedArea);
      expect(heldOwnerRef(mapped, 'acct:u1'), 'acct:u1');
    });
  });

  test('round 2: wrongly exempt stores are protected now', () {
    for (final (s, n) in [
      (LegacyStore.box, 'health_baselines_rolling'),
      (LegacyStore.box, 'lifeos_events'),
      (LegacyStore.box, 'lifeos_snapshots'),
      (LegacyStore.box, 'streak_user_status'),
      (LegacyStore.box, 'weekly_insights'),
      (LegacyStore.box, 'onboarding_flags'),
      (LegacyStore.setting, 'mcp.tokens.v1'),
      (LegacyStore.box, 'app_meta#consents'),
    ]) {
      expect(
        lookupLegacyKind(s, n)?.outcome,
        LegacyOutcome.protectedArea,
        reason: n,
      );
    }
    expect(kLegacyPartKeys['app_meta#consents'], ['crashReportingEnabled']);
  });

  test('round 2: a mapped entry must carry every scanned old field', () {
    const partial = LegacyKindEntry.mapsTo(
      LegacyStore.hive,
      'DailyTask',
      kKindIntent,
      carries: {'title': 'title', 'isCompleted': 'status'},
    );
    expect(_sourceFields(partial), containsAll(['title', 'progress']));
    expect(_lossOf(partial).join(), contains('progress'));
    const box = LegacyKindEntry.mapsTo(
      LegacyStore.box,
      'today_focus',
      kKindIntent,
      carries: {'title': 'title', 'status': 'status'},
    );
    expect(_lossOf(box).join(), contains('no scanned field list'));
    const drift = LegacyKindEntry.mapsTo(
      LegacyStore.drift,
      'Routines',
      kKindIntent,
      carries: {'title': 'title', 'id': 'id'},
    );
    expect(_sourceFields(drift), contains('frequency'));
    expect(_lossOf(drift), isNotEmpty);
  });

  group('L2-047: old Drift sources carried by kinds version 2', () {
    final mapped = [
      for (final e in kLegacyKindMap)
        if (e.outcome == LegacyOutcome.mapped) e,
    ];

    test('the sixteen daily Drift sources are mapped to version 2', () {
      expect(
        {for (final e in mapped) '${e.store.name}/${e.name}'},
        {
          for (final n in [
            'FinanceTransactions', 'HealthDailyLogs', 'GoalProgressLogs',
            'StudyDailyLogs', 'RoutineLogs', 'AssetMaintenanceRecords',
            'LongTermGoals', 'FinanceGoals', 'FinanceBudgets',
            'Subscriptions', 'Routines', 'AssetReminders',
            'ProgramEnrollments', 'Assets', 'PortfolioSnapshots',
            'PhysicalAssets', //
          ])
            'drift/$n',
        },
      );
      for (final e in mapped) {
        expect(e.kindVersion, 2, reason: e.name);
      }
    });

    test('every old column type fits its target type', () {
      for (final e in mapped) {
        expect(_typeMisfits(e), isEmpty, reason: e.name);
      }
      // The check itself: a real column into an integer field is caught.
      const wrong = LegacyKindEntry.mapsTo(
        LegacyStore.drift,
        'FinanceTransactions',
        kKindMovement,
        kindVersion: 2,
        carries: {'amount': 'amountMinor', 'date': 'localDay'},
      );
      expect(_typeMisfits(wrong).join(), contains('amount'));
      expect(_typeMisfits(wrong).join(), isNot(contains('date')));
    });

    test('no version 2 field is left without a source', () {
      for (final MapEntry(key: kind, value: versions)
          in kKindRegistry.entries) {
        final v2 = versions[2];
        // Memory 2 (L2-230) carries stores that are still protected.
        if (v2 == null || kind == kKindMemory) continue;
        final v1 = versions[1]!.fields.map((f) => f.name).toSet();
        final filled = {
          for (final e in mapped.where((e) => e.kind == kind)) ...[
            ...e.carries.values,
            ...e.sets.keys,
          ],
        };
        final dead = {
          for (final f in v2.fields)
            if (!v1.contains(f.name) && !filled.contains(f.name)) f.name,
        };
        expect(dead, isEmpty, reason: kind);
      }
    });

    test('the asset class comes from the source, one per source', () {
      final classes = {
        for (final e in mapped.where((e) => e.kind == kKindAsset))
          e.name: e.sets['assetClass'],
      };
      expect(classes, {
        'Assets': 'financial',
        'PortfolioSnapshots': 'snapshot',
        'PhysicalAssets': 'physical',
      });
      const bad = LegacyKindEntry.mapsTo(
        LegacyStore.drift,
        'X',
        kKindAsset,
        kindVersion: 2,
        sets: {'assetClass': 'vehicle'},
        carries: {'name': 'name'},
      );
      expect(_lossOf(bad, fields: {'name'}).join(), contains('vehicle'));
      const unset = LegacyKindEntry.mapsTo(
        LegacyStore.drift,
        'X',
        kKindAsset,
        kindVersion: 2,
        carries: {'name': 'name'},
      );
      expect(_lossOf(unset, fields: {'name'}).join(), contains('assetClass'));
      const twice = LegacyKindEntry.mapsTo(
        LegacyStore.drift,
        'X',
        kKindIntent,
        kindVersion: 2,
        carries: {'name': 'title', 'title': 'title'},
      );
      expect(
        _lossOf(twice, fields: {'name', 'title'}).join(),
        contains('share'),
      );
    });

    test('a child keeps the owner of its parent row', () {
      for (final e in mapped.where((e) => e.parent != null)) {
        expect(e.ownerSource, LegacyOwnerSource.parentRow, reason: e.name);
        expect(e.carries.containsKey('ownerRef'), isFalse, reason: e.name);
      }
      for (final e in mapped.where((e) => e.parent == null)) {
        expect(e.ownerSource, LegacyOwnerSource.ownerColumn, reason: e.name);
        expect(e.carries['ownerRef'], 'ownerRef', reason: e.name);
      }
    });
  });

  group('L2-047 6.1.1: scan fixes', () {
    test('Table overrides that are not columns are no fields', () {
      const body = """
  TextColumn get id => text()();
  IntColumn get waterMl => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [{id}];
  @override
  List<String> get customConstraints => ['CHECK (1)'];
  @override
  bool get withoutRowId => true;
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => false;
""";
      expect(_driftFieldsOf(body), {'id', 'waterMl'});
      // The real tables: the getter is gone from the scanned fields.
      for (final t in ['HealthDailyLogs', 'PortfolioSnapshots']) {
        final f = _sourceFields(
          LegacyKindEntry.protect(LegacyStore.drift, t, 'x'),
        )!;
        expect(f, isNot(contains('uniqueKeys')), reason: t);
        expect(f, contains('id'), reason: t);
      }
    });

    test('a plain class of the same name is never read as the Hive type', () {
      const plain = (
        path: 'a.dart',
        text: 'class Twin {\n  final String other;\n  Twin(this.other);\n}\n',
      );
      const hive = (
        path: 'b.dart',
        text:
            '@HiveType(typeId: 1)\nclass Twin {\n  @HiveField(0)\n'
            '  final String name;\n  @HiveField(1)\n  int sets = 0;\n}\n',
      );
      expect(_hiveFieldsIn([plain, hive], 'Twin'), {'name', 'sets'});
      expect(_hiveFieldsIn([hive, plain], 'Twin'), {'name', 'sets'});
      expect(_hiveFieldsIn([plain], 'Twin'), isNull);
      // The real twin: `WorkoutExercise` has a plain class in
      // lib/domain/models and the Hive one in daily_models.dart.
      final we = _sourceFields(
        const LegacyKindEntry.protect(LegacyStore.hive, 'WorkoutExercise', 'x'),
      );
      expect(we, {'name', 'setsReps', 'isCompleted'});
    });
  });

  group('round 3: settings catch-all and named old keys', () {
    LegacyKindEntry at(LegacySettingsArea a, String k) =>
        legacySettingEntry(a, k);
    bool isCatchAll(LegacyKindEntry e) =>
        kLegacySettingsCatchAll.containsValue(e.name) ||
        e.name == kLegacySecretLikeKey;

    test('an unknown key of every area is kept, held unclaimed', () {
      for (final a in LegacySettingsArea.values) {
        final e = at(a, 'brand_new_setting');
        expect(e.name, kLegacySettingsCatchAll[a], reason: a.name);
        expect(e.outcome, LegacyOutcome.protectedArea, reason: a.name);
        expect(targetFor(e, ''), LegacyOutcome.protectedArea);
        expect(heldOwnerRef(e, 'acct:x'), isEmpty, reason: a.name);
        expect(e.note.trim(), isNotEmpty);
      }
      // Personal meta: an unknown key names no owner, whatever its form;
      // only its own scope-keyed keys are found behind `<scope>::`.
      for (final k in [
        'u1::brand_new',
        'reminders::u1',
        'u1::chat_pending_notes_v1',
        'u1::aiTokenUsage',
      ]) {
        final pm = at(LegacySettingsArea.personalMeta, k);
        expect(pm.name, 'app_meta_personal#other', reason: k);
        expect(heldOwnerRef(pm, readOwnerRef(pm.ownerSource, k)), '');
      }
      expect(
        at(LegacySettingsArea.personalMeta, 'u1::reminders').name,
        'reminders',
      );
      // Every catch-all is a part of its box or a settings entry.
      final ss = lookupLegacyKind(LegacyStore.box, 'secure_settings')!;
      expect(ss.parts, contains('secure_settings#other'));
      final pmBox = lookupLegacyKind(LegacyStore.box, 'app_meta_personal')!;
      expect(pmBox.parts, contains('app_meta_personal#other'));
    });

    test('old keys the code still names reach their own entry', () {
      for (final MapEntry(:key, :value) in _oldNamedKeys.entries) {
        final text = _files.singleWhere((f) => f.path == value).text;
        expect(text, contains("'$key'"), reason: key);
        final e = at(LegacySettingsArea.preferences, key);
        expect(isCatchAll(e), isFalse, reason: key);
      }
      for (final k in {
        ...HiveBoxTransferValidator.secureSettingsUserKeys,
        ...HiveBoxTransferValidator.secureSettingsSystemKeys,
      }) {
        final e = at(LegacySettingsArea.secureSettings, k);
        expect(isCatchAll(e), isFalse, reason: k);
      }
      for (final (k, name, outcome) in [
        (
          'on_device_llm_opt_in',
          'on_device_llm_opt_in',
          LegacyOutcome.protectedArea,
        ),
        ('user.persona', 'user.persona', LegacyOutcome.protectedArea),
        (
          'user.persona.dashboards',
          'user.persona.<part>',
          LegacyOutcome.protectedArea,
        ),
        (
          'user.persona.selectedAt',
          'user.persona.<part>',
          LegacyOutcome.protectedArea,
        ),
        ('sb-abcdef-auth-token', 'sb-<ref>-auth-token', LegacyOutcome.exempt),
        (
          'supabase.auth.token-code-verifier',
          'supabase.auth.token-code-verifier',
          LegacyOutcome.exempt,
        ),
        (
          'gratitude_2026-01-02_l1',
          'gratitude_<day>_l<n>',
          LegacyOutcome.protectedArea,
        ),
        (
          'chat_pending_notes_v1::u1',
          'chat_pending_notes_v1',
          LegacyOutcome.protectedArea,
        ),
        (
          'capture_erase_v1::u1::42',
          'capture_erase_v1::<scope>::<id>',
          LegacyOutcome.exempt,
        ),
        (
          'lifeos_sync_key_v2_u1',
          'lifeos_sync_key_v<n>_<account>',
          LegacyOutcome.exempt,
        ),
        (
          'lifeos_sync_key_active_version_u1',
          'lifeos_sync_key_active_version_<account>',
          LegacyOutcome.exempt,
        ),
        (
          'memory.sensitive.health',
          'memory.sensitive.<category>',
          LegacyOutcome.protectedArea,
        ),
      ]) {
        final e = at(LegacySettingsArea.secureStorage, k);
        expect(e.name, name, reason: k);
        expect(e.outcome, outcome, reason: k);
      }
      // The erasure names these old preference forms.
      final erasure = _files
          .singleWhere(
            (f) => f.path == 'core/storage/private_preferences_erasure.dart',
          )
          .text;
      for (final lit in ["'sb-'", "'-auth-token'", "'user.persona.'"]) {
        expect(erasure, contains(lit));
      }
    });

    test('every named key reaches the entry of its own name', () {
      for (final e in kLegacyKindMap) {
        if (e.store != LegacyStore.setting || isCatchAll(e)) continue;
        if (e.name.contains('<')) continue;
        for (final a in LegacySettingsArea.values) {
          expect(at(a, e.name).name, e.name, reason: '${a.name}: ${e.name}');
        }
      }
    });

    test('a secret is named by its key only, never by a value', () {
      expect(
        at(LegacySettingsArea.secureStorage, 'some_vendor_refresh_token').name,
        kLegacySecretLikeKey,
      );
      final secret = at(LegacySettingsArea.preferences, 'x_api_key');
      expect(secret.name, kLegacySecretLikeKey);
      expect(secret.outcome, LegacyOutcome.protectedArea);
      expect(heldOwnerRef(secret, 'acct:x'), '');
      // In the personal areas the name decides nothing: the catch-all.
      expect(
        at(LegacySettingsArea.secureSettings, 'health_token_consent').name,
        'secure_settings#other',
      );
      // A token or key value: a long run of letters with several digits.
      bool valueLike(String t) => RegExp(r'[A-Za-z0-9+/=]{20,}')
          .allMatches(t)
          .any((m) => RegExp(r'\d').allMatches(m.group(0)!).length >= 3);
      expect(valueLike('sb-${'k3Fq9xZ2' * 3}-auth-token'), isTrue);
      for (final e in kLegacyKindMap) {
        expect(valueLike(e.name), isFalse, reason: e.name);
        expect(valueLike(e.note), isFalse, reason: e.note);
      }
    });
  });

  group('round 3: app_meta slices', () {
    late final _MetaWrites w;
    setUpAll(() => w = _metaWrites());

    test('the sync state of a slice is protected', () {
      final e = lookupLegacyKind(
        LegacyStore.box,
        'app_meta#scopes.sync_state',
      )!;
      expect(e.outcome, LegacyOutcome.protectedArea);
      expect(
        legacyAppMetaPart('legacyBackupKeep', inSlice: true),
        'app_meta#scopes.sync_state',
      );
      // Every key the restore calls the person's is in a non-exempt part.
      for (final k in HiveBoxTransferValidator.appMetaUserScopedKeys) {
        final p = legacyAppMetaPart(k, inSlice: true);
        expect(
          lookupLegacyKind(LegacyStore.box, p)!.outcome,
          isNot(LegacyOutcome.exempt),
          reason: '$k in $p',
        );
      }
      for (final k in HiveBoxTransferValidator.appMetaUserKeys) {
        final p = legacyAppMetaPart(k);
        expect(
          lookupLegacyKind(LegacyStore.box, p)!.outcome,
          isNot(LegacyOutcome.exempt),
          reason: '$k in $p',
        );
      }
    });

    test('the slice container is no part and never exempt', () {
      expect(w.top, contains(kLegacySliceContainer));
      expect(
        () => legacyAppMetaPart(kLegacySliceContainer),
        throwsArgumentError,
      );
      for (final p in lookupLegacyKind(LegacyStore.box, 'app_meta')!.parts) {
        expect(
          legacyPartKeys(p),
          isNot(contains(kLegacySliceContainer)),
          reason: p,
        );
      }
      expect(
        legacyAppMetaPart(kLegacySliceContainer, inSlice: true),
        'app_meta#scopes.other',
      );
      expect(legacyAppMetaPart('brandNewTop'), 'app_meta#other');
      // A container that is not a map is held whole.
      expect(legacyAppMetaContainerPart('broken'), 'app_meta#other');
      expect(legacyAppMetaContainerPart(null), 'app_meta#other');
      expect(legacyAppMetaContainerPart(<String, Object?>{}), isNull);
      expect(
        legacyAppMetaPart('brandNew', inSlice: true),
        'app_meta#scopes.other',
      );
      // Naming the container in the exempt part again is caught.
      final back = {
        ...kLegacyPartKeys,
        'app_meta#device_marks': [
          ...kLegacyPartKeys['app_meta#device_marks']!,
          kLegacySliceContainer,
        ],
      };
      expect(
        back.entries.where(
          (p) =>
              lookupLegacyKind(LegacyStore.box, p.key)!.outcome ==
                  LegacyOutcome.exempt &&
              p.value.contains(kLegacySliceContainer),
        ),
        isNotEmpty,
      );
    });
  });

  group('round 3: owners in the key', () {
    test('finance singletons read the owner from o:<owner>|<key>', () {
      LegacyOwnerSource of(String n) =>
          lookupLegacyKind(LegacyStore.box, n)!.ownerSource;
      expect(of('finance_prefs'), LegacyOwnerSource.ownerKeyPrefix);
      expect(
        of('finance_portfolio_snapshots'),
        LegacyOwnerSource.ownerKeyAndStamp,
      );
      const src = LegacyOwnerSource.ownerKeyPrefix;
      expect(readOwnerRef(src, 'o:acct:u1|budget_method'), 'acct:u1');
      expect(readOwnerRef(src, 'o:guest|budget_method'), 'guest');
      expect(readOwnerRef(src, 'reflect_done:2026-W01'), '');
      expect(readOwnerRef(src, 'o:acct:|x'), '');
      expect(readOwnerRef(src, 'o:acct:a::b|x'), '');
      expect(readOwnerRef(src, 'o:acct:u1'), '');
      // The old reading of the owner column lost it.
      expect(readOwnerRef(LegacyOwnerSource.ownerColumn, 'o:acct:u1|x'), '');
      // Snapshot days: key and stamp must agree.
      const day = 'o:acct:u1|2026-01-02T00:00:00.000';
      // Without the stamp the snapshot source reads no owner at all.
      expect(readOwnerRef(LegacyOwnerSource.ownerKeyAndStamp, day), '');
      expect(
        readQualifiedKeyOwner(day, stampRequired: true, stamped: 'acct:u1'),
        'acct:u1',
      );
      expect(
        readQualifiedKeyOwner(day, stampRequired: true, stamped: 'acct:u2'),
        '',
      );
      expect(readQualifiedKeyOwner(day, stampRequired: true), '');
      expect(readQualifiedKeyOwner(day, stamped: 'acct:u2'), '');
      // The key form and its users are the ones the code builds.
      String text(String end) =>
          _files.singleWhere((f) => f.path.endsWith(end)).text;
      expect(
        text('finance/domain/finance_owner_scope.dart'),
        contains(r"'o:$ownerRef|$key'"),
      );
      final users = {
        for (final f in _files)
          if (f.text.contains('FinanceOwnerEnvelope.qualifiedKey(') &&
              !f.path.endsWith('finance_owner_purge.dart') &&
              !f.path.endsWith('finance_export_owner_scope.dart'))
            f.path,
      };
      expect(users, {
        'features/finance/data/finance_prefs_store.dart',
        'features/finance/data/repositories/finance_repository.dart',
      });
      expect(text('finance_prefs_store.dart'), contains("'finance_prefs'"));
      expect(
        text('finance/data/repositories/finance_repository.dart'),
        contains('FinanceOwnerEnvelope.owns(raw, owner.ref)'),
      );
    });

    test('the pipe form names an owner only behind its prefix', () {
      const src = LegacyOwnerSource.scopeKeyOrPipe;
      expect(readOwnerRef(src, 'smartq|u1|sleep|hours'), 'acct:u1');
      expect(readOwnerRef(src, 'x|u1|a|b'), '');
      expect(readOwnerRef(src, 'smartqx|u1|a|b'), '');
      expect('$kLegacyPipePrefix|', 'smartq|');
    });
  });

  test('round 3: the scans see other receivers, untyped lists, counts', () {
    // A preference under another name is scanned through its declaration.
    const src = (
      path: 'x.dart',
      text:
          "late final SharedPreferences _store;\n"
          "final sharedPrefs = await SharedPreferences.getInstance();\n"
          "_store.getString('k_one'); sharedPrefs.setBool('k_two', true);",
    );
    expect(_prefsNames(src.text), containsAll(['_store', 'sharedPrefs']));
    final keys = {
      for (final re in _prefsCalls(src))
        for (final m in re.allMatches(src.text)) m.group(1),
    };
    expect(keys, containsAll(['k_one', 'k_two']));
    // An untyped const box list is read.
    final m = _boxCollection.firstMatch(
      "static const extraBoxNames = {'box_a', 'box_b'};",
    );
    expect(m?.group(1), 'extraBoxNames');
    // Hive fields that are `late` (not final) are read too.
    final growth = lookupLegacyKind(LegacyStore.hive, 'GrowthProfileModel')!;
    expect(_sourceFields(growth), containsAll(['careerGoal', 'lastUpdated']));
    // Every dynamic argument has a count and nothing else does.
    expect(_unresolvedCounts.keys.toSet(), {
      ..._dynamicBoxes.keys,
      ..._dynamicKeys.keys,
      ..._passThrough.keys,
    });
    expect(_unresolvedCounts.values.every((n) => n > 0), isTrue);
  });
}
