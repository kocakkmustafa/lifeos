// A record erased for good leaves the protected copy of the old store too
// (L2-031, L2-045). Writes only `legacy_holds`; the old store is only read.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_brain.dart';
import 'package:lifeos/data/repositories/legacy_erasure_log.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';

/// What the old store holds now under one source ref: [value], or nothing
/// (null). When the store cannot be read there is no answer at all.
typedef LegacyLive = ({LegacyCopyValue? value});

/// Reads one source ref of the old store; null = cannot be read now.
typedef LegacyLiveReader = Future<LegacyLive?> Function(String sourceRef);

/// Takes one erased record out of `legacy_holds`. The old store decides: a
/// hold whose old value is gone goes, a hold whose old value still stands (a
/// list without the erased entry, a day with its earlier mood) takes the
/// value of now, as the next copy would do. A hold the old store cannot
/// answer for stays. Holds of other owners are never read or changed.
class LegacyHoldEraser {
  LegacyHoldEraser(this.db, {required this.live, required this.ownsUnclaimed});

  final AppDatabase db;
  final LegacyLiveReader live;

  /// Are the old records without a named owner those of [ownerRef]?
  final bool Function(String ownerRef) ownsUnclaimed;

  static const _trackers = 'lifeos_categories';
  static const _trackerChildren = [
    'lifeos_category_entries',
    'lifeos_category_plans',
  ];

  /// Boxes with one record per key and many of them: a record is found by its
  /// key there, and their values are not searched for its id.
  static const _byKeyOnly = [
    ..._trackerChildren,
    'health_daily_entries',
    'finance_daily_entries',
  ];

  static final List<String> _boxes = [
    for (final e in kLegacyKindMap)
      if (e.store == LegacyStore.box &&
          e.outcome != LegacyOutcome.exempt &&
          !e.name.contains('#'))
        e.name,
  ];
  static final List<String> _tables = [
    for (final e in kLegacyKindMap)
      if (e.store == LegacyStore.drift && e.outcome != LegacyOutcome.exempt)
        legacyColumnOf(e.name),
  ];

  static String _scopeOf(String ownerRef) =>
      ownerRef.startsWith('acct:') ? ownerRef.substring(5) : ownerRef;

  /// Every ref under which the record [id] of [ownerRef] can be held itself.
  static List<String> _refsOf(String id, String ownerRef) {
    final scope = _scopeOf(ownerRef);
    const list = TrackerHiveExecutor.journalListId;
    return [
      for (final box in _boxes) ...[
        for (final key in [
          id,
          '$scope::$id',
          '$scope::$id::aside',
          'o:$ownerRef|$id',
        ])
          'hive/$box/${legacyHiveKeyRef(key)}',
      ],
      // The journal is one list per owner; its writers name it `<list>@<owner>`.
      if (id == '$list@$ownerRef')
        for (final key in [list, '$scope::$list'])
          'hive/lifeos/${legacyHiveKeyRef(key)}',
      for (final table in _tables) 'drift/$table/${legacyEncode([id])}',
      for (final table in const ['cells', 'edges'])
        for (final stored in [
          id,
          '$kLegacyBrainScopeMarker${ownerRef.length}:$ownerRef:$id',
        ])
          'brain/$table/$stored',
    ];
  }

  /// Takes the record [id] of [ownerRef] out of the copy. Repeatable.
  Future<void> erase(String id, String ownerRef) async {
    if (id.isEmpty || !isClaimedOwnerRef(ownerRef)) return;
    LegacyErasureLog.add(() => _erase(id, ownerRef));
    await _erase(id, ownerRef);
  }

  Future<void> _erase(String id, String ownerRef) async {
    final any = await db
        .customSelect('SELECT 1 FROM legacy_holds LIMIT 1')
        .get();
    if (any.isEmpty) return;
    await db.transaction(() async {
      final refs = _refsOf(id, ownerRef);
      final own = await _holds(
        ownerRef,
        'source_ref IN (${List.filled(refs.length, '?').join(',')})',
        refs,
      );
      for (final h in own) {
        await _settle(h, id, ownerRef, _Found.itself);
      }
      if (own.any((h) => h.sourceRef.startsWith('hive/$_trackers/'))) {
        for (final box in _trackerChildren) {
          for (final h in await _naming(id, ownerRef, 'hive/$box/')) {
            await _settle(h, id, ownerRef, _Found.child);
          }
        }
      }
      final skip = List.filled(_byKeyOnly.length, '?').join(',');
      for (final h in await _naming(
        id,
        ownerRef,
        'hive/',
        and: 'AND legacy_name NOT IN ($skip)',
        args: _byKeyOnly,
      )) {
        await _settle(h, id, ownerRef, _Found.inside);
      }
    });
  }

  /// Those of [ids] (trackers, entries or plans) that [ownerRef] still has in
  /// the copy: a clean-up that was cut finds what is left.
  Future<Set<String>> held(Iterable<String> ids, String ownerRef) async {
    final idOf = {
      for (final id in ids)
        for (final box in const [_trackers, ..._trackerChildren])
          'hive/$box/${legacyHiveKeyRef('${_scopeOf(ownerRef)}::$id')}': id,
    };
    final refs = idOf.keys.toList();
    final out = <String>{};
    for (var i = 0; i < refs.length; i += 500) {
      final part = refs.sublist(
        i,
        i + 500 > refs.length ? refs.length : i + 500,
      );
      for (final r
          in await db
              .customSelect(
                'SELECT source_ref FROM legacy_holds WHERE owner_ref = ? AND '
                'source_ref IN (${List.filled(part.length, '?').join(',')})',
                variables: [
                  Variable.withString(ownerRef),
                  for (final ref in part) Variable.withString(ref),
                ],
              )
              .get()) {
        out.add(idOf[r.read<String>('source_ref')]!);
      }
    }
    return out;
  }

  Future<List<_Hold>> _naming(
    String id,
    String ownerRef,
    String prefix, {
    String and = '',
    List<String> args = const [],
  }) {
    final text = jsonEncode(id);
    return _holds(
      ownerRef,
      'source_ref >= ? AND source_ref < ? $and AND instr(payload, ?) > 0',
      // '0' follows '/'.
      [
        prefix,
        '${prefix.substring(0, prefix.length - 1)}0',
        ...args,
        text.substring(1, text.length - 1),
      ],
    );
  }

  Future<List<_Hold>> _holds(
    String ownerRef,
    String where,
    List<String> args,
  ) async => [
    for (final r
        in await db
            .customSelect(
              'SELECT id, owner_ref, source_ref, payload FROM legacy_holds '
              "WHERE owner_ref IN (?, '') AND $where",
              variables: [
                Variable.withString(ownerRef),
                for (final a in args) Variable.withString(a),
              ],
            )
            .get())
      _Hold(
        r.read<String>('id'),
        r.read<String>('owner_ref'),
        r.read<String>('source_ref'),
        r.read<String>('payload'),
      ),
  ];

  Future<void> _settle(_Hold h, String id, String ownerRef, _Found how) async {
    if (h.payload == kLegacySealedPayload) return;
    final value = legacyDecode(h.payload);
    if (h.ownerRef.isEmpty && !_mayTouch(h.sourceRef, value, ownerRef)) return;
    final now = await live(h.sourceRef);
    if (now == null) return;
    final v = now.value;
    if (v != null && (v.ownerRef == h.ownerRef || v.ownerRef.isEmpty)) {
      try {
        return await _write(h, LegacyCopyPlan.holdOf(v).payload);
      } on LegacyCodecRefused {
        return; // no answer the copy could hold
      }
    }
    switch (how) {
      case _Found.itself:
        return _delete(h);
      case _Found.child:
        if (value is Map && _parentOf(value) == id) return _delete(h);
      case _Found.inside:
        final rest = _without(value, id);
        return identical(rest, _gone)
            ? _delete(h)
            : _write(h, legacyEncode(rest));
    }
  }

  /// An unclaimed hold: whoever its value or key names, else the owner of the
  /// old records that name nobody.
  bool _mayTouch(String sourceRef, Object? value, String ownerRef) {
    final scope = value is Map ? value['scope'] : null;
    if (scope is String) return scope == _scopeOf(ownerRef);
    final named = sourceRef.startsWith('brain/')
        ? legacyBrainNamedOwner(sourceRef, value)
        : legacyNamedOwner(sourceRef, value);
    return named.isEmpty || named == kLegacyBrainLegacyClaim
        ? ownsUnclaimed(ownerRef)
        : named == ownerRef;
  }

  Future<void> _write(_Hold h, String payload) async {
    if (payload == h.payload) return;
    await db.customStatement(
      'UPDATE legacy_holds SET payload = ? WHERE id = ?',
      [payload, h.id],
    );
  }

  Future<void> _delete(_Hold h) =>
      db.customStatement('DELETE FROM legacy_holds WHERE id = ?', [h.id]);

  static Object? _parentOf(Map<dynamic, dynamic> v) =>
      v['trackerId'] ?? v['categoryId'];

  static const Object _gone = Object();

  /// [v] without every part that is the record [id] or a copy of it; [_gone]
  /// when [v] itself is one. A mere mention of the id stays.
  static Object? _without(Object? v, String id) {
    if (v is Map) {
      if (v['id'] == id || v['entityId'] == id || _parentOf(v) == id) {
        return _gone;
      }
      return {
        for (final e in v.entries)
          if (e.key != id)
            if (_without(e.value, id) case final rest
                when !identical(rest, _gone))
              e.key: rest,
      };
    }
    if (v is List && v is! Uint8List) {
      return [
        for (final e in v)
          if (_without(e, id) case final rest when !identical(rest, _gone))
            rest,
      ];
    }
    return v;
  }
}

/// How a hold was found: it is the record, it belongs to the erased tracker,
/// or the record's id stands somewhere in its value.
enum _Found { itself, child, inside }

final class _Hold {
  const _Hold(this.id, this.ownerRef, this.sourceRef, this.payload);
  final String id;
  final String ownerRef;
  final String sourceRef;
  final String payload;
}
