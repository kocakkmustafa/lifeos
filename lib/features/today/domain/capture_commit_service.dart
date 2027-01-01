import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/capture/surface_key.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

export 'package:lifeos/domain/capture/surface_key.dart' show surfaceKey;

/// Onaylanan toplu girdinin sonucu. [outcomes] girişle aynı sırada; atlanan
/// (onaysız/eksik/yazılamayan) adayda null.
class CaptureCommitResult {
  const CaptureCommitResult({
    required this.outcomes,
    required this.written,
    this.ids = const [],
    this.healthRefused = false,
    this.onlyHealthRefused = false,
  });
  final List<CandidateWriteOutcome?> outcomes;

  /// Girişle aynı sırada aday deposu satır kimliği (yazılmayanda null);
  /// LIFE-UI-11 silme API'si bu kimlikle aday izini bulur.
  final List<String?> ids;

  /// Kalıcı kayda ve (ölçüm/finans türlerinde) mevcut yüzeye yazılan aday sayısı.
  final int written;

  /// The person did not agree to save health values: those were left out.
  final bool healthRefused;

  /// [healthRefused], and there was nothing else to write: told already, and
  /// nothing failed.
  final bool onlyHealthRefused;

  int get duplicates =>
      outcomes.where((o) => o == CandidateWriteOutcome.duplicateSource).length;

  /// Olası ikiz olduğu için YAZILMAYAN adayların indeksleri: kullanıcıya
  /// gösterilir; "yine de ekle" derse `allowTwinAt` ile yeniden gönderilir.
  List<int> get heldTwins => [
    for (var i = 0; i < outcomes.length; i++)
      if (outcomes[i] == CandidateWriteOutcome.possibleTwin) i,
  ];
}

class CaptureCurrencyChanged extends StateError {
  CaptureCurrencyChanged() : super('Capture currency changed before apply');
}

/// Geçmiş [day] gününde [from] kayıtlı; [to] onun yerine geçerdi. Kullanıcıya
/// sorulmadan hiçbir şey yazılmaz.
class MoodReplaceNeeded implements Exception {
  const MoodReplaceNeeded({
    required this.day,
    required this.from,
    required this.to,
  });
  final DateTime day;
  final int from;
  final int to;
}

/// LIFE-P0-03 — onaylı adayları yazar: kullanıcının zaten gördüğü yüzeyler
/// ([QuickCaptureApplyService], yalnız ölçüm/finans türleri) ve kalıcı aday
/// deposu (yazım anında `checkDuplicate`, ADR-0001 4b).
///
/// L2-040 — no step is taken back. Every capture gets one stable key
/// ([captureKey]: owner + the source's reference, or owner + the draft);
/// the row carries it as its source reference, so the store's unique
/// `(owner, source, source_ref)` holds the same capture once, and the old
/// surfaces (the store that counts) are written once per key. Order: checks
/// that need no write (value, duplicate, twin), then the old surfaces, then
/// the row. A cut anywhere is finished by the next commit of the same draft;
/// the same draft confirmed twice gives one result. Fatura/randevu/garanti/
/// dekont adayları yalnız depoya yazılır: onay bir finans kaydı DEĞİLDİR
/// (kesin finans yazımı ayrı, açık bir adımdır; ADR-0002).
class CaptureCommitService {
  const CaptureCommitService({
    required this._store,
    required this._legacy,
    this._pastMood,
    this._currentOwner,
  });

  final CaptureCandidateStore _store;
  final QuickCaptureApplyService _legacy;

  /// The owner the session writes for now. The caller resolved [commit]'s
  /// `ownerRef` earlier (before a tap's awaits); a different one now means
  /// the account changed in between, and nothing is written.
  final String Function()? _currentOwner;

  /// Commits of one owner's capture key run one after another, so two
  /// concurrent commits of the same draft see each other's result.
  static final _running = <String, Future<void>>{};

  /// [body] learns whether another commit of [id] ran before it.
  static Future<T> _oneAtATime<T>(
    String id,
    Future<T> Function(bool waited) body,
  ) async {
    var waited = false;
    while (true) {
      final before = _running[id];
      if (before == null) break;
      waited = true;
      await before;
    }
    final done = body(waited);
    final mark = done.then<void>((_) {}, onError: (Object _) {});
    _running[id] = mark;
    try {
      return await done;
    } finally {
      if (identical(_running[id], mark)) _running.remove(id);
    }
  }

  /// GEÇMİŞ bir günün kayıtlı ruh hâli; yoksa ya da gün bugünse null.
  final Future<int?> Function(DateTime day)? _pastMood;

  /// [day] yalnız günü olmayan adaylar içindir; adayın kendi günü önceliklidir
  /// (aynı partide iki ayrı gün olabilir). Geçmiş bir günün ruh hâlini
  /// değiştirecek aday [replaceMood] olmadan [MoodReplaceNeeded] fırlatır;
  /// o durumda partiden hiçbir şey yazılmaz.
  Future<CaptureCommitResult> commit(
    List<CaptureCandidate> candidates, {
    required DateTime day,
    required String ownerRef,
    String? currencyCode,
    Set<int> allowTwinAt = const {},
    bool replaceMood = false,
    List<String?>? draftIds,
  }) async {
    assert(draftIds == null || draftIds.length == candidates.length);
    final revision = BackupLifecycle.revision;
    void checkOwner() {
      if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
        throw const BackupOperationCancelled();
      }
    }

    checkOwner();
    // Synchronously with the revision above: the owner the caller named is
    // still the session's, or the account changed since the tap.
    final current = _currentOwner;
    if (current != null && current() != ownerRef) {
      throw const BackupOperationCancelled();
    }
    // Tüm partiyi herhangi bir yazımdan ÖNCE doğrula: uyuşmayan tek satır
    // başka bir satırın yazılıp taslağın silinmesine yol açmasın.
    for (final c in candidates) {
      if (c.canPersist && !captureCandidateCurrencyMatches(c, currencyCode)) {
        throw CaptureCurrencyChanged();
      }
    }
    if (!replaceMood) {
      for (final c in candidates) {
        if (c.kind != CandidateKind.mood || !c.canPersist) continue;
        final from = await _pastMood?.call(c.date ?? day);
        final to = c.amount!.toInt();
        if (from != null && from != to) {
          throw MoodReplaceNeeded(day: c.date ?? day, from: from, to: to);
        }
      }
      checkOwner();
    }

    // Asked once for the whole batch; without the consent the health values
    // are left out and everything else is written.
    final healthOk =
        !candidates.any((c) => c.canPersist && _isHealth(c)) ||
        await HealthValueConsent.given();
    checkOwner();

    final outcomes = List<CandidateWriteOutcome?>.filled(
      candidates.length,
      null,
    );
    final ids = List<String?>.filled(candidates.length, null);
    var written = 0;
    // Rows the duplicate and twin checks compare with; a row written in this
    // batch joins them (a second equal scan of one batch is held as a twin).
    final known = await _store.confirmedFor(ownerRef);
    checkOwner();
    for (var i = 0; i < candidates.length; i++) {
      final source = candidates[i];
      if (!source.canPersist) continue;
      if (!healthOk && _isHealth(source)) {
        outcomes[i] = CandidateWriteOutcome.notPersistable;
        continue;
      }
      final c = withCaptureKey(
        source,
        ownerRef: ownerRef,
        occurrence: _occurrence(candidates, i),
        draftId: draftIds?[i],
      );
      final legacy = legacyEntryOf(c);
      if (legacy != null &&
          !QuickCaptureApplyService.accepts(legacy, currencyCode)) {
        // The surface would refuse the value: nothing is written anywhere.
        outcomes[i] = CandidateWriteOutcome.notPersistable;
        continue;
      }
      // Documents and receipt scans (no source reference): a second scan of
      // the same receipt must not count twice; the person is asked.
      final checkTwin =
          source.kind.isDocument ||
          source.provenance.source == CaptureSource.photoOcr;
      switch (checkDuplicate(c, known)) {
        case DuplicateVerdict.identicalSource:
          outcomes[i] = CandidateWriteOutcome.duplicateSource;
          continue;
        case DuplicateVerdict.possibleTwin:
          if (checkTwin && !allowTwinAt.contains(i)) {
            outcomes[i] = CandidateWriteOutcome.possibleTwin;
            continue;
          }
        case DuplicateVerdict.none:
          break;
      }
      checkOwner();
      final ref = c.provenance.effectiveRef!;
      final result = await _oneAtATime(jsonEncode([ownerRef, ref]), (
        waited,
      ) async {
        // A commit of the same key that ran meanwhile: its row stands.
        if (waited &&
            checkDuplicate(c, await _store.confirmedFor(ownerRef)) ==
                DuplicateVerdict.identicalSource) {
          return null;
        }
        checkOwner();
        if (legacy != null) {
          final stands = await _legacy.applyOnce(
            legacy,
            c.date ?? day,
            key: surfaceKey(ownerRef, ref),
            currencyCode: currencyCode,
          );
          checkOwner();
          // Refused by the surface (its entry was cancelled or erased
          // since): no record stands, so no row either.
          if (!stands) {
            return const CandidateWriteResult(
              CandidateWriteOutcome.notPersistable,
            );
          }
        }
        // The checks above already ran; the store's unique source reference
        // still holds a concurrent second commit of the same key to one row.
        return _store.write(c, ownerRef: ownerRef, checkTwin: false);
      });
      checkOwner();
      if (result == null) {
        outcomes[i] = CandidateWriteOutcome.duplicateSource;
        continue;
      }
      outcomes[i] = result.outcome;
      if (!result.written) continue;
      ids[i] = result.id;
      known.add(c);
      written++;
    }
    return CaptureCommitResult(
      outcomes: outcomes,
      written: written,
      ids: ids,
      healthRefused: !healthOk,
      onlyHealthRefused: !healthOk && candidates.every(_isHealth),
    );
  }

  static bool _isHealth(CaptureCandidate c) => switch (legacyEntryOf(c)?.type) {
    null => false,
    final type => QuickCaptureApplyService.isHealth(type),
  };

  /// How many earlier candidates of [all] are the same capture as [i] (same
  /// draft, same words): two equal lines of one message stay two records.
  static int _occurrence(List<CaptureCandidate> all, int i) {
    final key = _draftParts(all[i]);
    var n = 0;
    for (var j = 0; j < i; j++) {
      if (_sameList(_draftParts(all[j]), key)) n++;
    }
    return n;
  }

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Prefix of the source reference a capture without its own reference gets.
const captureKeyPrefix = 'capture:';

/// L2-040 — the stable key of one capture of [ownerRef]. With a source
/// reference (a file digest, a calendar event) the key is that reference, so
/// the same source of the same owner is one capture whatever the draft.
/// Without one it is derived from the owner and the draft: source, the
/// draft's creation second (the draft store keeps seconds), kind, words,
/// value, and the draft's own stable id [draftId] when the caller keeps one
/// (a Nehir draft is committed alone, so two equal lines of one message
/// differ only by it), else [occurrence] (how many equal lines came before
/// in the batch). The same draft confirmed again gives the same key; two
/// drafts never do.
String captureKey(
  CaptureCandidate c, {
  required String ownerRef,
  int occurrence = 0,
  String? draftId,
}) {
  final ref = c.provenance.effectiveRef;
  if (ref != null) return ref;
  final parts = [
    ownerRef,
    ..._draftParts(c),
    if (draftId != null) 'draft:$draftId' else '$occurrence',
  ];
  final digest = sha256.convert(utf8.encode(jsonEncode(parts))).toString();
  return '$captureKeyPrefix${digest.substring(0, 40)}';
}

List<String> _draftParts(CaptureCandidate c) => [
  c.provenance.source.wireName,
  '${c.provenance.createdAt.toUtc().millisecondsSinceEpoch ~/ 1000}',
  c.kind.name,
  c.raw,
  c.fingerprint,
];

/// [c] with its [captureKey] as the source reference (unchanged when it has
/// its own reference).
CaptureCandidate withCaptureKey(
  CaptureCandidate c, {
  required String ownerRef,
  int occurrence = 0,
  String? draftId,
}) {
  if (c.provenance.effectiveRef != null) return c;
  final p = c.provenance;
  return CaptureCandidate(
    kind: c.kind,
    raw: c.raw,
    amount: c.amount,
    unit: c.unit,
    date: c.date,
    status: c.status,
    provenance: SourceProvenance(
      source: p.source,
      createdAt: p.createdAt,
      confidence: p.confidence,
      sourceRef: captureKey(
        c,
        ownerRef: ownerRef,
        occurrence: occurrence,
        draftId: draftId,
      ),
      userConfirmed: p.userConfirmed,
      confirmedAt: p.confirmedAt,
      editHistory: p.editHistory,
    ),
  );
}

/// Mevcut hızlı-kayıt yüzeyine yönlendirilen türler; belge türleri null.
CapturedEntry? legacyEntryOf(CaptureCandidate c) {
  final type = switch (c.kind) {
    CandidateKind.expense => CaptureType.expense,
    CandidateKind.income => CaptureType.income,
    CandidateKind.water => CaptureType.water,
    CandidateKind.sleep => CaptureType.sleep,
    CandidateKind.caffeine => CaptureType.caffeine,
    CandidateKind.workout => CaptureType.workout,
    CandidateKind.steps => CaptureType.steps,
    CandidateKind.mood => CaptureType.mood,
    _ => null,
  };
  if (type == null) return null;
  return CapturedEntry(type: type, raw: c.raw, amount: c.amount, unit: c.unit);
}
