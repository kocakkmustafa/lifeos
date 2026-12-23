import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

/// Onaylanan toplu girdinin sonucu. [outcomes] girişle aynı sırada; atlanan
/// (onaysız/eksik/yazılamayan) adayda null.
class CaptureCommitResult {
  const CaptureCommitResult({
    required this.outcomes,
    required this.written,
    this.ids = const [],
  });
  final List<CandidateWriteOutcome?> outcomes;

  /// Girişle aynı sırada aday deposu satır kimliği (yazılmayanda null);
  /// LIFE-UI-11 silme API'si bu kimlikle aday izini bulur.
  final List<String?> ids;

  /// Kalıcı kayda ve (ölçüm/finans türlerinde) mevcut yüzeye yazılan aday sayısı.
  final int written;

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

/// LIFE-P0-03 — onaylı adayları yazar: önce kalıcı aday deposu (yazım anında
/// `checkDuplicate`, ADR-0001 4b), sonra — yalnız ölçüm/finans türlerinde —
/// kullanıcının zaten gördüğü yüzeylere ([QuickCaptureApplyService]).
///
/// Sıra bilinçlidir: aday satırı önce yazılır; aşağı akış yazımı başarısız
/// olursa o satır geri alınır, böylece "satır var ama bakiye yok" ya da
/// yeniden denemede çift etki oluşmaz. Fatura/randevu/garanti/dekont
/// adayları yalnız depoya yazılır: onay bir finans kaydı DEĞİLDİR (kesin finans
/// yazımı ayrı, açık bir adımdır; ADR-0002).
class CaptureCommitService {
  const CaptureCommitService({
    required this._store,
    required this._legacy,
    this._pastMood,
  });

  final CaptureCandidateStore _store;
  final QuickCaptureApplyService _legacy;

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
  }) async {
    final revision = BackupLifecycle.revision;
    void checkOwner() {
      if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
        throw const BackupOperationCancelled();
      }
    }

    checkOwner();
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

    final outcomes = List<CandidateWriteOutcome?>.filled(
      candidates.length,
      null,
    );
    final ids = List<String?>.filled(candidates.length, null);
    var written = 0;
    for (var i = 0; i < candidates.length; i++) {
      final c = candidates[i];
      if (!c.canPersist) continue;
      checkOwner();
      final result = await _store.write(
        c,
        ownerRef: ownerRef,
        // Belge türleri ve fiş taraması (kaynak başvurusu yok): aynı fişin ikinci
        // taraması bakiyeyi iki kez etkilemesin, kullanıcıya sorulur.
        checkTwin:
            c.kind.isDocument || c.provenance.source == CaptureSource.photoOcr,
        allowTwin: allowTwinAt.contains(i),
      );
      checkOwner();
      outcomes[i] = result.outcome;
      if (!result.written) continue;
      ids[i] = result.id;

      final legacy = legacyEntryOf(c);
      if (legacy == null) {
        written++;
        continue;
      }
      try {
        final n = await _legacy.apply(
          [legacy],
          c.date ?? day,
          currencyCode: currencyCode,
        );
        if (n == 0) {
          // Mevcut yüzey reddetti (geçersiz değer): kalıcı satır da kalmaz.
          await _store.remove(result.id!, ownerRef: ownerRef);
          outcomes[i] = CandidateWriteOutcome.notPersistable;
          ids[i] = null;
        } else {
          written++;
        }
      } on Object {
        await _store.remove(result.id!, ownerRef: ownerRef);
        rethrow;
      }
    }
    return CaptureCommitResult(outcomes: outcomes, written: written, ids: ids);
  }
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
