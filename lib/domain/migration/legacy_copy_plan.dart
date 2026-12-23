/// What the copy of the old store reads, and where each old value goes
/// (L2-045, `requests/L2-045.md` sections 2 and 3). PURE: no store is opened.
///
/// A source yields [LegacyCopyValue]s in the order of its keys; each value
/// already knows its entry of the map (`legacy_kind_map.dart`) and the owner
/// read from its own owner source, never from the active account. The data
/// layer writes them into `legacy_holds` ([LegacyCopyPlan.holdOf]).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';

/// Payload of a hold whose value stays in its secure store (section 2,
/// secret-like keys): the key name is kept, the value is never read.
const String kLegacySealedPayload = r'{"$sealed":true}';

/// Reason of an aside row of an owned box (L2-018 `<scope>::<id>::aside`).
const String kLegacyAsideReason = 'earlier version kept aside';

/// One old value as the copy sees it.
final class LegacyCopyValue {
  const LegacyCopyValue({
    required this.sourceRef,
    required this.entry,
    required this.ownerRef,
    required this.value,
    this.aside = false,
    this.doubt,
  });

  /// `'hive/<box>/<key>'`, `'drift/<table>/<pk>'`, `'brain/<table>/<id>'`,
  /// `'setting/<area>/<key>'`.
  final String sourceRef;
  final LegacyKindEntry entry;

  /// Held owner (`heldOwnerRef`): `'guest'`, `'acct:<id>'` or `''`.
  final String ownerRef;
  final Object? value;

  /// An earlier same-day row kept aside by an owned box.
  final bool aside;

  /// Why the owner of this one value is in doubt (held unclaimed, named in
  /// the hold's reason); null when its entry's own owner source decided.
  final String? doubt;

  /// A secret-like key: only its name is held.
  bool get sealed => entry.name == kLegacySecretLikeKey;

  /// Copied at all? Exempt entries are not (cache, counters, key material).
  bool get copied => entry.outcome != LegacyOutcome.exempt;

  String get reason => aside
      ? kLegacyAsideReason
      : (doubt == null ? entry.note : 'owner in doubt: $doubt');
}

/// One read step of a source: at most `limit` old entries after a cursor.
final class LegacyCopyPage {
  const LegacyCopyPage(this.values, this.lastKey, {required this.done});

  /// Values of the entries read (one entry may give several values, e.g. the
  /// slices of `app_meta`); exempt values are included and skipped later.
  final List<LegacyCopyValue> values;

  /// Cursor after this page; null when nothing was read.
  final String? lastKey;

  /// True when no entry follows [lastKey].
  final bool done;
}

/// A store of the old app the copy walks: one Hive box, one Drift table, one
/// settings area. [read] is called with the cursor of the last finished
/// batch and must give the entries strictly after it, in a stable order.
abstract interface class LegacyCopySource {
  /// `hive`, `drift` or `setting`.
  String get store;

  /// Box, table or area name.
  String get name;

  Future<LegacyCopyPage> read({String? after, required int limit});
}

/// An old store that exists but cannot be read at the copy (a box on disk
/// that is not open). It holds nothing and is reported as a difference of
/// the unclaimed values, so the handover waits; it is never skipped.
final class LegacyUnreadableSource implements LegacyCopySource {
  const LegacyUnreadableSource(this.store, this.name, this.reason);

  @override
  final String store;

  @override
  final String name;

  final String reason;

  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      const LegacyCopyPage([], null, done: true);
}

/// Money of one old value for the reconcile (section 3, step 3): amount per
/// currency; `''` when the source names no currency.
typedef LegacyMoneyOf = Map<String, num> Function(Object? value);

/// The row of `legacy_holds` a value becomes (without id and time).
final class LegacyHoldDraft {
  const LegacyHoldDraft({
    required this.ownerRef,
    required this.sourceRef,
    required this.legacyStore,
    required this.legacyName,
    required this.reason,
    required this.payload,
  });
  final String ownerRef;
  final String sourceRef;
  final String legacyStore;
  final String legacyName;
  final String reason;
  final String payload;
}

/// Counts of one (store, name, owner) of a plan or a run.
final class LegacyCopyCount {
  LegacyCopyCount(this.store, this.name, this.ownerRef);
  final String store;
  final String name;
  final String ownerRef;
  int values = 0;
  int refused = 0;
}

abstract final class LegacyCopyPlan {
  /// The hold of [v]; throws [LegacyCodecRefused] when the value cannot be
  /// held without loss (then nothing of it is copied).
  static LegacyHoldDraft holdOf(LegacyCopyValue v) => LegacyHoldDraft(
    ownerRef: v.ownerRef,
    sourceRef: v.sourceRef,
    legacyStore: v.entry.store.name,
    legacyName: v.entry.name,
    reason: v.reason,
    payload: v.sealed ? kLegacySealedPayload : legacyEncode(v.value),
  );

  /// Step 1 (no writes): walks every source to its end and counts values
  /// per (store, name, owner), refused ones apart.
  static Future<List<LegacyCopyCount>> plan(
    List<LegacyCopySource> sources, {
    int limit = 200,
  }) async {
    final out = <String, LegacyCopyCount>{};
    for (final s in sources) {
      String? after;
      while (true) {
        final page = await s.read(after: after, limit: limit);
        for (final v in page.values.where((v) => v.copied)) {
          final c = out.putIfAbsent(
            '${s.store}\u0000${s.name}\u0000${v.ownerRef}',
            () => LegacyCopyCount(s.store, s.name, v.ownerRef),
          );
          try {
            holdOf(v);
            c.values++;
          } on LegacyCodecRefused {
            c.refused++;
          }
        }
        if (page.done || page.lastKey == null) break;
        after = page.lastKey;
      }
    }
    return out.values.toList();
  }

  /// SHA-256 over `(source_ref, payload)` pairs sorted by source ref; one
  /// value set has one digest whatever order it was read in.
  static String digest(Iterable<(String, String)> pairs) {
    final sorted = pairs.toList()..sort((a, b) => a.$1.compareTo(b.$1));
    final sink = StringBuffer();
    for (final (ref, payload) in sorted) {
      sink
        ..write(jsonEncode(ref))
        ..write('\n')
        ..write(payload)
        ..write('\n');
    }
    return sha256.convert(utf8.encode(sink.toString())).toString();
  }

  /// Sums per currency over values ordered by source ref (the same order on
  /// both sides, so equal values give exactly equal sums).
  static Map<String, num> sums(
    Iterable<(String, Object?)> values,
    LegacyMoneyOf moneyOf,
  ) {
    final sorted = values.toList()..sort((a, b) => a.$1.compareTo(b.$1));
    final out = <String, num>{};
    for (final (_, v) in sorted) {
      moneyOf(v).forEach((cur, amount) {
        out[cur] = (out[cur] ?? 0) + amount;
      });
    }
    return out;
  }
}

/// Key part of a source ref for a Hive key: `s:<text>` or `i:<int>`, so a
/// string key `'5'` and an int key `5` never meet.
String legacyHiveKeyRef(Object key) => key is int ? 'i:$key' : 's:$key';

/// Entry of one key of the box [box] (store `box`): the box entry, or for a
/// split box the part that names the key's family (`<scope>::<family>` or a
/// bare `<family>`), else the box's `#other` part. Null for a box the map
/// does not know (the copy reports it and copies nothing of it).
LegacyKindEntry? legacyBoxEntry(String box, String key) {
  final e = lookupLegacyKind(LegacyStore.box, box);
  if (e == null || e.outcome != LegacyOutcome.split) return e;
  if (e.partStore != LegacyStore.box) return null;
  final segs = key.split('::');
  final family = segs.length >= 2 ? segs[1] : key;
  for (final part in e.parts) {
    for (final k in legacyPartKeys(part)) {
      if (k == kLegacyOtherKeys) continue;
      if (_patternOf(k).hasMatch(family)) {
        return lookupLegacyKind(LegacyStore.box, part);
      }
    }
  }
  return lookupLegacyKind(LegacyStore.box, '$box#other');
}

RegExp _patternOf(String family) => RegExp(
  '^${family.split(RegExp('<[^>]+>')).map(RegExp.escape).join('.+')}\$',
);

/// Owner of the value [value] under [key] of entry [e], read only from the
/// entry's owner source; `''` when none is named.
String legacyOwnerOf(LegacyKindEntry e, String key, Object? value) {
  final stamp = value is Map ? value['_financeOwnerV1'] : null;
  final raw = switch (e.ownerSource) {
    LegacyOwnerSource.ownerColumn => stamp is String ? stamp : '',
    LegacyOwnerSource.ownerKeyAndStamp => readQualifiedKeyOwner(
      key,
      stampRequired: true,
      stamped: stamp,
    ),
    final src => readOwnerRef(src, key),
  };
  return heldOwnerRef(e, raw);
}

/// Owner any part of a hold names, whatever owner it was held under: the
/// key read by its entry's own owner source (an `o:<owner>|` prefix also
/// without its stamp) and an owner stamp in the value. `''` when nothing
/// names one. A claim by another owner is refused (L2-045 section 2). When
/// the key and the stamp name two different owners, [kLegacyOwnersDisagree]
/// is returned: no person can claim that hold.
String legacyNamedOwner(String sourceRef, Object? value) {
  final stamp = value is Map ? value['_financeOwnerV1'] : null;
  final key = _keyNamedOwner(sourceRef);
  if (stamp is String && isClaimedOwnerRef(stamp)) {
    return key.isEmpty || key == stamp ? stamp : kLegacyOwnersDisagree;
  }
  return key;
}

/// Named owner of a hold whose key and stamp name two owners: matches none.
const String kLegacyOwnersDisagree = '\u0000owners-disagree';

String _keyNamedOwner(String sourceRef) {
  final parts = sourceRef.split('/');
  if (parts.length < 3) return '';
  final rest = parts.sublist(2).join('/');
  switch (parts.first) {
    case 'setting':
      final area = LegacySettingsArea.values
          .where((a) => a.name == parts[1])
          .firstOrNull;
      return _keyOwner(
        area == null ? null : legacySettingEntry(area, rest),
        rest,
      );
    case 'hive':
      if (parts[1] == 'app_meta' || !rest.startsWith('s:')) return '';
      final key = rest.substring(2);
      final area = switch (parts[1]) {
        'secure_settings' => LegacySettingsArea.secureSettings,
        'app_meta_personal' => LegacySettingsArea.personalMeta,
        _ => null,
      };
      return _keyOwner(
        area != null
            ? legacySettingEntry(area, key)
            : legacyBoxEntry(parts[1], key),
        key,
      );
    default:
      return '';
  }
}

String _keyOwner(LegacyKindEntry? e, String key) {
  final prefixed = readQualifiedKeyOwner(key);
  if (prefixed.isNotEmpty) return prefixed;
  final src = e?.ownerSource ?? LegacyOwnerSource.scopeKey;
  return switch (src) {
    LegacyOwnerSource.ownerColumn ||
    LegacyOwnerSource.ownerKeyPrefix ||
    LegacyOwnerSource.ownerKeyAndStamp => '',
    _ => readOwnerRef(src, key),
  };
}

/// True for the `<scope>::<id>::aside` key of an owned box (L2-018).
bool legacyIsAsideKey(String key) {
  final segs = key.split('::');
  return segs.length == 3 && segs.last == 'aside';
}
