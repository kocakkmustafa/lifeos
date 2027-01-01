// L2-046: the brain (cells and their relations) as copy sources of the
// protected area (`requests/L2-045.md` section 2). Only reads. A cell's owner
// is its owner stamp; a relation (edge) has none and belongs to the one owner
// of its ends. Whatever is in doubt is held unclaimed with its doubt named;
// nothing is dropped and nothing is given to another person.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';

/// The brain's own names the copy reads (the data layer may not import a
/// feature; `legacy_copy_brain_test.dart` holds them equal to
/// `BrainIdScope`, `BrainCellOwnership` and `BrainFinanceOwnership`).
const String kLegacyBrainScopeMarker = '~o1:';
const String kLegacyBrainOwnerKey = 'ownerRef';
const String kLegacyBrainFinanceOwnerKey = 'financeOwnerRef';
const Set<String> kLegacyBrainFinanceKinds = {'spending'};

/// Owner of one stored cell row as the copy holds it, and the doubt when
/// none can be named without a guess (then the owner is `''`).
typedef LegacyBrainOwner = ({String owner, String? doubt});

/// Owner named by a scoped physical id (`~o1:<len>:<owner>:<id>`), or null.
String? legacyBrainScopedOwner(String physicalId) {
  const marker = kLegacyBrainScopeMarker;
  if (!physicalId.startsWith(marker)) return null;
  final colon = physicalId.indexOf(':', marker.length);
  if (colon < 0) return null;
  final len = int.tryParse(physicalId.substring(marker.length, colon));
  if (len == null || len < 0 || colon + 1 + len > physicalId.length) {
    return null;
  }
  final owner = physicalId.substring(colon + 1, colon + 1 + len);
  return physicalId.startsWith('$marker$len:$owner:') ? owner : null;
}

/// The owner of a cell row: the stamp the app reads (`financeOwnerRef` for a
/// finance cell, else `ownerRef`), when it is a claimed owner and the stored
/// id names no other one. Every other cell is held unclaimed, its doubt
/// named.
LegacyBrainOwner legacyBrainCellOwner(Map<String, Object?> row) {
  final c = _cellNamed(row);
  return (owner: c.doubt == null ? c.named : '', doubt: c.doubt);
}

/// Who may claim a cell hold: the owner it names; [kLegacyOwnersDisagree]
/// (nobody) when its parts disagree or it names no valid owner where the app
/// shows it to nobody; [kLegacyBrainLegacyClaim] for an unstamped cell the
/// app shows only to the device's legacy claimant.
String legacyBrainCellNamedOwner(Map<String, Object?> row) =>
    _cellNamed(row).named;

/// Named owner of an unstamped, non-finance cell: only the device's legacy
/// claimant (`BrainLegacyClaim`, a kept or final decision) may claim it, and
/// not when its scoped id names another owner.
const String kLegacyBrainLegacyClaim = '\u0000brain-legacy-claim';

const String _nobody = kLegacyOwnersDisagree;

({String named, String? doubt}) _cellNamed(Map<String, Object?> row) {
  final id = '${row['id']}';
  final scoped = legacyBrainScopedOwner(id);
  Object? data;
  try {
    data = jsonDecode('${row['data_json']}');
  } on FormatException {
    data = null;
  }
  if (data is! Map) {
    return (named: scoped ?? _nobody, doubt: 'cell data not readable');
  }
  final fin = data[kLegacyBrainFinanceOwnerKey];
  final own = data[kLegacyBrainOwnerKey];
  final finance =
      kLegacyBrainFinanceKinds.contains(row['kind']) ||
      data.containsKey(kLegacyBrainFinanceOwnerKey);
  const disagree = 'owner stamp and stored id name different owners';
  // The app reads a finance cell by `financeOwnerRef` only; one with only
  // `ownerRef` is shown to nobody, and only that owner may claim it.
  if (finance && fin is! String) {
    if (own is! String) {
      return (named: _nobody, doubt: 'finance cell has no owner stamp');
    }
    if (!isClaimedOwnerRef(own) || (scoped != null && scoped != own)) {
      return (named: _nobody, doubt: 'finance cell has no finance stamp');
    }
    return (named: own, doubt: 'finance cell has no finance stamp');
  }
  if (finance && own is String && fin != own) {
    return (named: _nobody, doubt: disagree);
  }
  final stamp = finance ? fin : own;
  if (stamp is! String) {
    // The app shows it only to the legacy claimant, whatever its id says.
    return (named: kLegacyBrainLegacyClaim, doubt: 'cell has no owner stamp');
  }
  if (!isClaimedOwnerRef(stamp)) {
    return (named: _nobody, doubt: 'cell owner stamp is not an owner');
  }
  if (scoped != null && scoped != stamp) {
    return (named: _nobody, doubt: disagree);
  }
  return (named: stamp, doubt: null);
}

/// The owner of a relation: the one owner its ends name. An end with a cell
/// row names the cell's owner; an end without a row names the owner of its
/// scoped id, a plain id names nobody. An end whose cell is unclaimed, two
/// different owners, or no owner at all: held unclaimed, the doubt named.
LegacyBrainOwner legacyBrainEdgeOwner(
  Map<String, Object?> edge,
  Map<String, Map<String, Object?>> cells,
) {
  final owners = <String>{};
  for (final end in [edge['from_cell_id'], edge['to_cell_id']]) {
    final cell = cells['$end'];
    if (cell != null) {
      final o = legacyBrainCellOwner(cell).owner;
      if (o.isEmpty) {
        return (owner: '', doubt: 'relation end has no owner');
      }
      owners.add(o);
      continue;
    }
    final scoped = legacyBrainScopedOwner('$end');
    // A broken scoped id is foreign to every owner in the app.
    if (scoped == null && !'$end'.startsWith(kLegacyBrainScopeMarker)) {
      continue;
    }
    if (scoped == null || !isClaimedOwnerRef(scoped)) {
      return (owner: '', doubt: 'relation end has no owner');
    }
    owners.add(scoped);
  }
  if (owners.length > 1) {
    return (owner: '', doubt: 'relation ends have different owners');
  }
  if (owners.isEmpty) {
    return (owner: '', doubt: 'relation ends name no owner');
  }
  return (owner: owners.single, doubt: null);
}

const LegacyKindEntry _unknownFamily = LegacyKindEntry.protect(
  LegacyStore.brain,
  'unknown family',
  'cell of a family the map does not name; kept whole',
  LegacyOwnerSource.ownerStamp,
);

const LegacyKindEntry _edgesFallback = LegacyKindEntry.protect(
  LegacyStore.drift,
  'Edges',
  'no owner stamp: owner of both end cells; differ or unstamped = unclaimed',
  LegacyOwnerSource.parentRow,
);

/// One table of the brain database (`cells` or `edges`), read by rowid.
/// Source refs are `brain/<table>/<id>`; the value is the whole row.
class BrainTableCopySource implements LegacyCopySource {
  BrainTableCopySource(this.db, this.table)
    : assert(table == 'cells' || table == 'edges');

  final GeneratedDatabase db;
  final String table;

  @override
  String get store => 'brain';

  @override
  String get name => table;

  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) =>
      _read(after: after, limit: limit);

  /// The row the table holds now under the stored id [id]; null when gone.
  Future<LegacyCopyValue?> rowOf(String id) async =>
      (await _read(limit: 1, id: id)).values.firstOrNull;

  Future<LegacyCopyPage> _read({
    String? after,
    required int limit,
    String? id,
  }) async {
    final rows = await db
        .customSelect(
          'SELECT rowid AS "__rowid", * FROM "$table" '
          '${after == null ? '' : 'WHERE rowid > ? '}'
          '${id == null ? '' : 'WHERE id = ? '}ORDER BY rowid LIMIT ?',
          variables: [
            if (after != null) Variable.withInt(legacyRowidOf(after)),
            if (id != null) Variable.withString(id),
            Variable.withInt(limit),
          ],
        )
        .get();
    final data = [
      for (final r in rows) Map<String, Object?>.of(r.data)..remove('__rowid'),
    ];
    final ends = table == 'edges' ? await _endCells(data) : const {};
    final values = <LegacyCopyValue>[];
    for (final row in data) {
      final LegacyKindEntry entry;
      final LegacyBrainOwner who;
      if (table == 'cells') {
        entry =
            lookupLegacyKind(LegacyStore.brain, '${row['family']}') ??
            _unknownFamily;
        who = legacyBrainCellOwner(row);
      } else {
        entry = lookupLegacyKind(LegacyStore.drift, 'Edges') ?? _edgesFallback;
        who = legacyBrainEdgeOwner(row, ends.cast());
      }
      values.add(
        LegacyCopyValue(
          sourceRef: 'brain/$table/${row['id']}',
          entry: entry,
          ownerRef: heldOwnerRef(entry, who.owner),
          value: row,
          doubt: who.doubt,
        ),
      );
    }
    return LegacyCopyPage(
      values,
      rows.isEmpty
          ? null
          : legacyRowidCursor(rows.last.data['__rowid']! as int),
      done: rows.length < limit,
    );
  }

  /// The cell rows the ends of [edges] point at (id, kind, data_json).
  Future<Map<String, Map<String, Object?>>> _endCells(
    List<Map<String, Object?>> edges,
  ) async {
    final ids = {
      for (final e in edges) ...['${e['from_cell_id']}', '${e['to_cell_id']}'],
    }.toList();
    final out = <String, Map<String, Object?>>{};
    // Within SQLite's variable limit per query.
    for (var i = 0; i < ids.length; i += 400) {
      final part = ids.sublist(i, i + 400 > ids.length ? ids.length : i + 400);
      final rows = await db
          .customSelect(
            'SELECT id, kind, data_json FROM cells WHERE id IN '
            '(${List.filled(part.length, '?').join(',')})',
            variables: [for (final id in part) Variable.withString(id)],
          )
          .get();
      for (final r in rows) {
        out[r.read<String>('id')] = r.data;
      }
    }
    return out;
  }
}

/// The owner a brain hold names for a claim (`brain/cells/<id>`): `''` when
/// it names none, [kLegacyOwnersDisagree] when it names two. A relation
/// names the owners of its scoped end ids; its end cells are checked by the
/// claim against their own holds.
String legacyBrainNamedOwner(String sourceRef, Object? value) {
  if (value is! Map) return _nobody;
  final row = value.cast<String, Object?>();
  if (sourceRef.startsWith('brain/cells/')) {
    return legacyBrainCellNamedOwner(row);
  }
  final owners = <String>{};
  for (final end in [row['from_cell_id'], row['to_cell_id']]) {
    if (!'$end'.startsWith(kLegacyBrainScopeMarker)) continue;
    final o = legacyBrainScopedOwner('$end');
    owners.add(o != null && isClaimedOwnerRef(o) ? o : _nobody);
  }
  if (owners.length > 1) return _nobody;
  return owners.firstOrNull ?? '';
}

/// Cursor that sorts as text in the order of the rowid, negative rowids
/// included: rowid + 2^63 as 20 unsigned digits.
String legacyRowidCursor(int rowid) =>
    (BigInt.from(rowid) + _shift).toString().padLeft(20, '0');

int legacyRowidOf(String cursor) => (BigInt.parse(cursor) - _shift).toInt();

final BigInt _shift = BigInt.one << 63;
