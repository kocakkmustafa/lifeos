import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/pending_draft_store.dart';

/// LIFE-UX-05d — [PendingDraftStore]'un Drift gerçeklemesi. Tablo onaylı kayıt
/// tablosundan ayrıdır; burada hiçbir şey kayıt sayılmaz.
class DriftPendingDraftStore implements PendingDraftStore {
  DriftPendingDraftStore(this._db);

  final AppDatabase _db;

  @override
  Future<List<PendingDraftRecord>> load({required String ownerRef}) async {
    _requireOwner(ownerRef);
    final rows =
        await (_db.select(_db.pendingCaptureDrafts)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..orderBy([
                (t) => OrderingTerm.asc(t.position),
                (t) => OrderingTerm.asc(t.createdAt),
              ]))
            .get();
    return [for (final row in rows) ?_fromRow(row)];
  }

  @override
  Future<void> save(
    PendingDraftRecord draft, {
    required String ownerRef,
  }) async {
    _requireOwner(ownerRef);
    final c = draft.candidate;
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.pendingCaptureDrafts,
      )..where((t) => t.id.equals(draft.id))).getSingleOrNull();
      // Kimlik yalnız PK: başka sahibin satırı asla devralınmaz/ezilmez.
      if (existing != null && existing.ownerRef != ownerRef) return;
      var position = existing?.position;
      if (position == null) {
        final maxExpr = _db.pendingCaptureDrafts.position.max();
        final max =
            await (_db.selectOnly(_db.pendingCaptureDrafts)
                  ..addColumns([maxExpr])
                  ..where(_db.pendingCaptureDrafts.ownerRef.equals(ownerRef)))
                .map((r) => r.read(maxExpr))
                .getSingle();
        position = (max ?? 0) + 1;
      }
      await _db
          .into(_db.pendingCaptureDrafts)
          .insertOnConflictUpdate(
            PendingCaptureDraftsCompanion.insert(
              id: draft.id,
              ownerRef: ownerRef,
              sourceText: draft.sourceText,
              kind: c.kind.name,
              rawText: c.raw,
              amount: Value(c.amount),
              unit: Value(c.unit),
              date: Value(c.dateKey),
              source: c.provenance.source.wireName,
              sourceRef: Value(c.provenance.sourceRef),
              confidence: c.provenance.confidence,
              editHistoryJson: Value(_editsJson(c)),
              createdAt: c.provenance.createdAt,
              defaultDay: _ymd(draft.defaultDay),
              checked: Value(draft.checked),
              twinWaiting: Value(draft.twinWaiting),
              position: position,
            ),
          );
    });
  }

  @override
  Future<void> remove(String id, {required String ownerRef}) async {
    _requireOwner(ownerRef);
    await RecordErasureHook.left('drift/$_table', id, ownerRef);
    await (_db.delete(
      _db.pendingCaptureDrafts,
    )..where((t) => t.id.equals(id) & t.ownerRef.equals(ownerRef))).go();
  }

  static const _table = 'pending_capture_drafts';

  static void _requireOwner(String ownerRef) {
    if (ownerRef.trim().isEmpty) {
      throw ArgumentError.value(ownerRef, 'ownerRef', 'boş olamaz');
    }
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _editsJson(CaptureCandidate c) => jsonEncode([
    for (final e in c.provenance.editHistory)
      {
        'at': e.at.toIso8601String(),
        'field': e.field,
        'from': e.from,
        'to': e.to,
      },
  ]);

  /// Tanınmayan tür/kaynak ya da bozuk gün → null (satır atlanır, silinmez).
  static PendingDraftRecord? _fromRow(PendingCaptureDraftRow row) {
    final kind = CandidateKind.values.asNameMap()[row.kind];
    final source = CaptureSource.values
        .where((s) => s.wireName == row.source)
        .firstOrNull;
    final day = DateTime.tryParse(row.defaultDay);
    if (kind == null || source == null || day == null) return null;
    final edits = <EditRecord>[];
    try {
      for (final e in jsonDecode(row.editHistoryJson) as List<dynamic>) {
        final m = e as Map<String, dynamic>;
        edits.add(
          EditRecord(
            at: DateTime.parse(m['at'] as String),
            field: m['field'] as String,
            from: m['from'] as String?,
            to: m['to'] as String?,
          ),
        );
      }
    } on Object {
      // Bozuk iz taslağı düşürmez; düzenleme geçmişi boş sayılır.
      edits.clear();
    }
    return PendingDraftRecord(
      id: row.id,
      sourceText: row.sourceText,
      defaultDay: DateTime(day.year, day.month, day.day),
      checked: row.checked,
      twinWaiting: row.twinWaiting,
      candidate: CaptureCandidate(
        kind: kind,
        raw: row.rawText,
        amount: row.amount,
        unit: row.unit,
        date: row.date == null ? null : DateTime.tryParse(row.date!),
        provenance: SourceProvenance(
          source: source,
          sourceRef: row.sourceRef,
          createdAt: row.createdAt,
          confidence: row.confidence.clamp(0.0, 1.0),
          editHistory: edits,
        ),
      ),
    );
  }
}
