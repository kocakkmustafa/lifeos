import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';

/// LIFE-P0-03 — [CaptureCandidateStore]'un Drift gerçeklemesi. Çift-yazma
/// denetimi ve yazım tek işlemde; veritabanı ayrıca `(owner_ref, source,
/// source_ref)` benzersizliğiyle yarış durumuna karşı sert kapı tutar.
class DriftCaptureCandidateStore
    implements CaptureCandidateStore, CaptureCandidateAmender {
  DriftCaptureCandidateStore(this._db, {this._uuid = const Uuid()});

  final AppDatabase _db;
  final Uuid _uuid;

  @override
  Future<CandidateWriteResult> write(
    CaptureCandidate candidate, {
    required String ownerRef,
    bool checkTwin = true,
    bool allowTwin = false,
  }) async {
    _requireOwner(ownerRef);
    if (!candidate.canPersist) {
      return const CandidateWriteResult(CandidateWriteOutcome.notPersistable);
    }
    try {
      return await _db.transaction(() async {
        final ref = candidate.provenance.effectiveRef;
        final fingerprint = candidate.fingerprint;
        final rows =
            await (_db.select(_db.captureCandidates)..where(
                  (t) =>
                      t.ownerRef.equals(ownerRef) &
                      (t.fingerprint.equals(fingerprint) |
                          (ref == null
                              ? const Constant(false)
                              : t.sourceRef.equals(ref) &
                                    t.source.equals(
                                      candidate.provenance.source.wireName,
                                    ))),
                ))
                .get();
        final existing = [for (final row in rows) ?_fromRow(row)];
        switch (checkDuplicate(candidate, existing)) {
          case DuplicateVerdict.identicalSource:
            return const CandidateWriteResult(
              CandidateWriteOutcome.duplicateSource,
            );
          case DuplicateVerdict.possibleTwin:
            if (checkTwin && !allowTwin) {
              return const CandidateWriteResult(
                CandidateWriteOutcome.possibleTwin,
              );
            }
          case DuplicateVerdict.none:
            break;
        }
        final id = _uuid.v4();
        await _db
            .into(_db.captureCandidates)
            .insert(
              CaptureCandidatesCompanion.insert(
                id: id,
                ownerRef: ownerRef,
                kind: candidate.kind.name,
                rawText: candidate.raw,
                amount: Value(candidate.amount),
                unit: Value(candidate.unit),
                date: Value(candidate.dateKey),
                source: candidate.provenance.source.wireName,
                sourceRef: Value(ref),
                confidence: candidate.provenance.confidence,
                fingerprint: fingerprint,
                editHistoryJson: Value(_editsJson(candidate)),
                createdAt: candidate.provenance.createdAt,
                confirmedAt: candidate.provenance.confirmedAt!,
              ),
            );
        return CandidateWriteResult(CandidateWriteOutcome.written, id: id);
      });
    } on Object catch (e) {
      // Yarış: başka bir yazım aynı kaynağı arada yazdı → sert kapı.
      if (e.toString().contains('UNIQUE constraint failed')) {
        return const CandidateWriteResult(
          CandidateWriteOutcome.duplicateSource,
        );
      }
      rethrow;
    }
  }

  /// LIFE-UX-05c: onaylı BELGE adayında tutar/tarih düzeltmesi. Satır yerinde
  /// güncellenir (şema yok); parmak izi yeniden hesaplanır; eski değer
  /// `edit_history_json` izindedir. Ham metin/tür/kaynak/onay anı değişmez.
  @override
  Future<CandidateAmendOutcome> amend(
    CaptureCandidate before,
    CaptureCandidate after, {
    required String ownerRef,
  }) async {
    _requireOwner(ownerRef);
    if (!before.kind.isDocument ||
        !after.canPersist ||
        after.kind != before.kind ||
        after.raw != before.raw ||
        after.provenance.source != before.provenance.source ||
        after.provenance.confirmedAt != before.provenance.confirmedAt) {
      return CandidateAmendOutcome.notAmendable;
    }
    final a = after.amount;
    if (a != null && (!a.isFinite || a <= 0)) {
      return CandidateAmendOutcome.invalidValue;
    }
    final onceki = before.provenance.editHistory;
    final sonraki = after.provenance.editHistory;
    if (sonraki.length < onceki.length ||
        [
          for (var i = 0; i < onceki.length; i++)
            if (sonraki[i].at != onceki[i].at ||
                sonraki[i].field != onceki[i].field ||
                sonraki[i].from != onceki[i].from ||
                sonraki[i].to != onceki[i].to)
              i,
        ].isNotEmpty) {
      return CandidateAmendOutcome.invalidValue;
    }
    final d = after.date;
    if (d != null &&
        (before.date == null || before.dateKey != after.dateKey) &&
        futureRecordDate(after.kind, d, DateTime.now())) {
      return CandidateAmendOutcome.futureNotAllowed;
    }
    return _db.transaction(() async {
      final rows =
          await (_db.select(_db.captureCandidates)..where(
                (t) =>
                    t.ownerRef.equals(ownerRef) &
                    t.fingerprint.equals(before.fingerprint) &
                    t.rawText.equals(before.raw) &
                    t.createdAt.equals(before.provenance.createdAt) &
                    t.confirmedAt.equals(before.provenance.confirmedAt!),
              ))
              .get();
      if (rows.isEmpty) return CandidateAmendOutcome.notFound;
      await (_db.update(_db.captureCandidates)..where(
            (t) => t.id.equals(rows.first.id) & t.ownerRef.equals(ownerRef),
          ))
          .write(
            CaptureCandidatesCompanion(
              amount: Value(after.amount),
              date: Value(after.dateKey),
              fingerprint: Value(after.fingerprint),
              editHistoryJson: Value(_editsJson(after)),
            ),
          );
      return CandidateAmendOutcome.amended;
    });
  }

  static String _editsJson(CaptureCandidate c) => jsonEncode([
    for (final e in c.provenance.editHistory)
      {
        'at': e.at.toIso8601String(),
        'field': e.field,
        'from': e.from,
        'to': e.to,
      },
  ]);

  @override
  Future<void> remove(String id, {required String ownerRef}) async {
    _requireOwner(ownerRef);
    await (_db.delete(
      _db.captureCandidates,
    )..where((t) => t.id.equals(id) & t.ownerRef.equals(ownerRef))).go();
  }

  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) async {
    _requireOwner(ownerRef);
    final rows =
        await (_db.select(_db.captureCandidates)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..orderBy([(t) => OrderingTerm.desc(t.confirmedAt)]))
            .get();
    return [for (final row in rows) ?_fromRow(row)];
  }

  static void _requireOwner(String ownerRef) {
    if (ownerRef.trim().isEmpty) {
      throw ArgumentError.value(ownerRef, 'ownerRef', 'boş olamaz');
    }
  }

  /// Tanınmayan tür/kaynak (gelecekteki sürümden) karşılaştırmaya girmez.
  static CaptureCandidate? _fromRow(CaptureCandidateRow row) {
    final kind = CandidateKind.values.asNameMap()[row.kind];
    final source = CaptureSource.values
        .where((s) => s.wireName == row.source)
        .firstOrNull;
    if (kind == null || source == null) return null;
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
      // Bozuk iz karşılaştırmayı etkilemez; kayıt yine de sayılır.
    }
    return CaptureCandidate(
      kind: kind,
      raw: row.rawText,
      amount: row.amount,
      unit: row.unit,
      date: row.date == null ? null : DateTime.tryParse(row.date!),
      status: CandidateStatus.confirmed,
      provenance: SourceProvenance(
        source: source,
        sourceRef: row.sourceRef,
        createdAt: row.createdAt,
        confidence: row.confidence.clamp(0.0, 1.0),
        userConfirmed: true,
        confirmedAt: row.confirmedAt,
        editHistory: edits,
      ),
    );
  }
}
