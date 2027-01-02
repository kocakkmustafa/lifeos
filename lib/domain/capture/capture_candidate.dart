import 'package:lifeos/domain/compute/quick_capture_parser.dart';

/// LIFE-P0-02 — aday kayıt (candidate capture) + kaynak izi (source
/// provenance) sözleşmesi. Saf Dart: data katmanından ve Drift'ten import
/// YOK (architecture_check). Ana talimat §5.2: AI/ayrıştırıcı yapısal gerçeğin
/// yazma yetkilisi değildir; aday çıkarır, kullanıcı onaylar, uygulama doğrular.
///
/// Bu dosya yalnız sözleşmeyi taşır; kalıcı depoya yazım (Drift şeması)
/// ADR-0001'e göre LIFE-P0-03'te, geri alma planıyla birlikte gelir.

/// Kaydın kaynağı (ana talimat §5.2 listesi).
enum CaptureSource {
  userManual('user_manual'),
  importCsv('import_csv'),
  healthkit('healthkit'),
  calendar('calendar'),
  photoOcr('photo_ocr'),
  parsedAi('parsed_ai');

  const CaptureSource(this.wireName);

  /// Kalıcı/serileştirilmiş ad; sürümler arası değişmez.
  final String wireName;
}

/// Aday türü. İlk dokuz değer mevcut [CaptureType] ile birebir; dört yeni tür
/// (fatura, randevu, garanti, belge/dekont) §5.4 senaryo 1–2 için gerekir.
enum CandidateKind {
  expense,
  income,
  water,
  sleep,
  caffeine,
  workout,
  steps,
  mood,
  bill,
  appointment,
  warranty,
  receipt,

  /// A cost that comes back, with its name and its rhythm (L2-058, M20). Only
  /// the quick entry offers it; it is written into the subscriptions table,
  /// never into the capture store.
  subscription,
  unknown;

  /// Tutarı/miktarı zorunlu olan türler. `bill` ve `receipt` için tutar
  /// isteğe bağlıdır ("12'sinde internet faturam var" tutarsız olabilir);
  /// `appointment` ve `warranty` miktar taşımaz.
  bool get requiresAmount =>
      this == expense ||
      this == income ||
      this == water ||
      this == sleep ||
      this == caffeine ||
      this == workout ||
      this == steps ||
      this == mood ||
      this == subscription;

  /// Tarihi zorunlu olan türler (tarih belirsizse sorulur/işaretlenir).
  bool get requiresDate =>
      this == bill || this == appointment || this == warranty;

  /// Belge benzeri türler: aynı belgenin tekrar yüklenmesi (ikiz) kullanıcıya
  /// gösterilir. Ölçüm/finans satırları ("su 250" iki kez) meşru tekrardır; onlar
  /// için yalnız açık kaynak eşleşmesi engeller.
  bool get isDocument => requiresDate || this == receipt;

  /// Günü ileriye bakan belge (randevu, garanti): içindeki çözülemeyen gün
  /// ("on the weekend") kendi sorusudur, mesajın öbür kayıtlarını açmaz.
  bool get looksAhead => this == appointment || this == warranty;
}

enum CandidateStatus { pending, confirmed, rejected }

/// Bir alanın kullanıcı tarafından değiştirildiğinin izi.
class EditRecord {
  const EditRecord({required this.at, required this.field, this.from, this.to});

  final DateTime at;
  final String field;
  final String? from;
  final String? to;
}

/// Bir adayın nereden geldiği ve ne kadar güvenildiği.
class SourceProvenance {
  const SourceProvenance({
    required this.source,
    required this.createdAt,
    required this.confidence,
    this.sourceRef,
    this.userConfirmed = false,
    this.confirmedAt,
    this.editHistory = const [],
  }) : assert(confidence >= 0 && confidence <= 1, 'confidence 0..1 olmalı');

  final CaptureSource source;

  /// Aynı kaynağı iki kez yazmamak için kararlı başvuru (ör. dosya özeti,
  /// takvim olay kimliği). Boş dize "başvuru yok" sayılır ([effectiveRef]).
  final String? sourceRef;
  final DateTime createdAt;
  final double confidence;
  final bool userConfirmed;

  /// Kullanıcının onay anı; onaylanmadıysa null.
  final DateTime? confirmedAt;
  final List<EditRecord> editHistory;

  /// Boş/yalnız-boşluk başvuruyu null sayar (iki ayrı belgeyi eşlemez).
  String? get effectiveRef {
    final ref = sourceRef?.trim();
    return (ref == null || ref.isEmpty) ? null : ref;
  }

  SourceProvenance copyWith({
    bool? userConfirmed,
    DateTime? confirmedAt,
    bool clearConfirmedAt = false,
    List<EditRecord>? editHistory,
  }) => SourceProvenance(
    source: source,
    createdAt: createdAt,
    confidence: confidence,
    sourceRef: sourceRef,
    userConfirmed: userConfirmed ?? this.userConfirmed,
    confirmedAt: clearConfirmedAt ? null : (confirmedAt ?? this.confirmedAt),
    editHistory: List.unmodifiable(editHistory ?? this.editHistory),
  );
}

enum DuplicateVerdict {
  /// Eşleşen kayıt yok.
  none,

  /// İçerik parmak izi aynı: ikiz olabilir; kullanıcıya gösterilir, karar onun.
  possibleTwin,

  /// Aynı kaynak (`source` + `sourceRef`) zaten yazılmış: ikinci yazım engellenir
  /// (bakiye iki kez etkilenmez).
  identicalSource,
}

/// Onaylanmadan kalıcı kayda dönüşmeyen aday.
class CaptureCandidate {
  const CaptureCandidate({
    required this.kind,
    required this.raw,
    required this.provenance,
    this.amount,
    this.unit,
    this.date,
    this.status = CandidateStatus.pending,
  });

  /// Mevcut ayrıştırıcı çıktısını sözleşmeye taşır. Belirsiz satır
  /// (`confident == false`) düşük güvenle işaretlenir.
  factory CaptureCandidate.fromCapturedEntry(
    CapturedEntry entry, {
    required DateTime createdAt,
    CaptureSource source = CaptureSource.userManual,
    String? sourceRef,
    DateTime? date,
  }) {
    return CaptureCandidate(
      kind: _kindFor(entry.type),
      raw: entry.raw,
      amount: entry.amount,
      unit: entry.unit,
      date: date,
      provenance: SourceProvenance(
        source: source,
        sourceRef: sourceRef,
        createdAt: createdAt,
        confidence: entry.confident ? 1.0 : 0.4,
      ),
    );
  }

  /// Kalıcı depoda saklanan takvim günü (`YYYY-MM-DD`); tarihsizse null.
  String? get dateKey => date == null ? null : _ymd(date!);

  /// Çevresindeki metin kuşku düşürdü (parçanın kendisi açık olsa da): bu
  /// güven parça tek başına yeniden okununca da yükselmez, kayıt sorulur.
  static const double contextDoubt = 0.3;

  /// Bu eşiğin altı önizlemede "gözden geçir" olarak vurgulanır.
  static const double reviewThreshold = 0.7;

  final CandidateKind kind;
  final String raw;
  final double? amount;
  final String? unit;

  /// Takvim günü (saat dilimi etkisini önlemek için yalnız y/m/d kullanılır).
  final DateTime? date;
  final SourceProvenance provenance;
  final CandidateStatus status;

  /// Eksik ya da geçersiz zorunlu alanlar (boşsa onaya hazır). Tutar sonlu ve
  /// pozitif olmalı (NaN/∞ geçersiz); ruh hâli 1–5 aralığında olmalı.
  List<String> get missingFields => [
    if (kind == CandidateKind.unknown) 'kind',
    if (kind.requiresAmount && !_validAmount) 'amount',
    if (kind.requiresDate && date == null) 'date',
  ];

  bool get _validAmount {
    final a = amount;
    if (a == null || !a.isFinite || a <= 0) return false;
    if (kind == CandidateKind.mood && (a < 1 || a > 5)) return false;
    return true;
  }

  /// Güven eşiğin altındaysa (NaN dahil) ya da alan eksikse gözden geçirilir.
  bool get needsReview =>
      status == CandidateStatus.pending &&
      (!(provenance.confidence >= reviewThreshold) || missingFields.isNotEmpty);

  /// Kalıcı depoya yazılabilir mi: yalnız açıkça onaylanmış (durum, kullanıcı
  /// onayı ve onay anı) ve eksiksiz. Kalıcı katman yalnız `canPersist` olanı
  /// kabul etmelidir.
  bool get canPersist =>
      status == CandidateStatus.confirmed &&
      provenance.userConfirmed &&
      provenance.confirmedAt != null &&
      missingFields.isEmpty;

  /// İçerik parmak izi (olası ikiz tespiti): tür, tutar (2 hane), birim
  /// (küçük harf), yerel takvim günü. Tarihli belge türlerinde (fatura,
  /// randevu, garanti, dekont) ham metin dahil edilmez: aynı belgenin iki
  /// ayrı fotoğrafı da eşleşir. Diğer türlerde normalize ham metin dahildir.
  /// Kaynak başvurusu parmak izine girmez; o ayrıca [checkDuplicate] ile sert
  /// eşleşir.
  String get fingerprint {
    final amountPart = amount == null || !amount!.isFinite
        ? ''
        : amount!.toStringAsFixed(2);
    final datePart = date == null ? '' : _ymd(date!);
    final documentLike = kind.requiresDate || kind == CandidateKind.receipt;
    final rawPart = documentLike ? '' : _normalize(raw);
    return '${kind.name}|$amountPart|${_normalize(unit ?? '')}|$datePart|$rawPart';
  }

  /// Kullanıcı onayı. Eksik alan varsa [StateError] fırlatır: sessizce
  /// düzeltme/uydurma yok (ana talimat §5.2). Onay anı izde saklanır.
  CaptureCandidate confirm(DateTime at) {
    if (status == CandidateStatus.rejected) {
      throw StateError('Reddedilmiş aday onaylanamaz');
    }
    final missing = missingFields;
    if (missing.isNotEmpty) {
      throw StateError('Eksik alan: ${missing.join(', ')}');
    }
    return _copy(
      status: CandidateStatus.confirmed,
      provenance: provenance.copyWith(userConfirmed: true, confirmedAt: at),
    );
  }

  /// The same candidate, its words written as [raw].
  CaptureCandidate withWords(String raw) => _copy(raw: raw);

  CaptureCandidate reject() => _copy(status: CandidateStatus.rejected);

  /// Kullanıcı düzenlemesi: izi tutar, onayı sıfırlar (düzenlenen kayıt yeniden
  /// onaylanır). Reddedilmiş aday düzenlenemez (diriltme yok).
  CaptureCandidate edited({
    double? amount,
    String? unit,
    DateTime? date,
    required DateTime at,
  }) {
    if (status == CandidateStatus.rejected) {
      throw StateError('Reddedilmiş aday düzenlenemez');
    }
    final edits = <EditRecord>[
      ...provenance.editHistory,
      if (amount != null && amount != this.amount)
        EditRecord(
          at: at,
          field: 'amount',
          from: '${this.amount}',
          to: '$amount',
        ),
      if (unit != null && unit != this.unit)
        EditRecord(at: at, field: 'unit', from: this.unit, to: unit),
      if (date != null && (this.date == null || _ymd(date) != _ymd(this.date!)))
        EditRecord(
          at: at,
          field: 'date',
          from: this.date == null ? null : _ymd(this.date!),
          to: _ymd(date),
        ),
    ];
    return CaptureCandidate(
      kind: kind,
      raw: raw,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      date: date ?? this.date,
      status: CandidateStatus.pending,
      provenance: provenance.copyWith(
        userConfirmed: false,
        clearConfirmedAt: true,
        editHistory: edits,
      ),
    );
  }

  /// ONAYLI kaydın sonradan düzeltilmesi (LIFE-UX-05c). Onay durumu ve onay anı
  /// KORUNUR (kayıt Onaylı kalır); eski değer [EditRecord] izinde saklanır, yani
  /// düzeltme veri kaybı değildir. Yalnız tutar ve tarih; ham metin, tür ve
  /// kaynak değişmez. Onaylı olmayan adayda [StateError] (taslak için [edited]).
  CaptureCandidate amended({
    double? amount,
    DateTime? date,
    required DateTime at,
  }) {
    if (status != CandidateStatus.confirmed) {
      throw StateError('Yalnız onaylı aday sonradan düzeltilir');
    }
    if (amount != null && (!amount.isFinite || amount <= 0)) {
      throw ArgumentError.value(amount, 'amount', 'sonlu ve pozitif olmalı');
    }
    if (date != null && futureRecordDate(kind, date, at)) {
      throw FutureRecordDate();
    }
    final amountChanged = amount != null && amount != this.amount;
    final dateChanged =
        date != null && (this.date == null || _ymd(date) != _ymd(this.date!));
    final edits = <EditRecord>[
      ...provenance.editHistory,
      if (amountChanged)
        EditRecord(
          at: at,
          field: 'amount',
          from: this.amount == null ? null : '${this.amount}',
          to: '$amount',
        ),
      if (dateChanged)
        EditRecord(
          at: at,
          field: 'date',
          from: this.date == null ? null : _ymd(this.date!),
          to: _ymd(date),
        ),
    ];
    return CaptureCandidate(
      kind: kind,
      raw: raw,
      amount: amountChanged ? amount : this.amount,
      unit: unit,
      date: dateChanged ? date : this.date,
      status: CandidateStatus.confirmed,
      provenance: provenance.copyWith(editHistory: edits),
    );
  }

  CaptureCandidate _copy({
    String? raw,
    CandidateStatus? status,
    SourceProvenance? provenance,
  }) => CaptureCandidate(
    kind: kind,
    raw: raw ?? this.raw,
    amount: amount,
    unit: unit,
    date: date,
    status: status ?? this.status,
    provenance: provenance ?? this.provenance,
  );

  static CandidateKind _kindFor(CaptureType type) => switch (type) {
    CaptureType.expense => CandidateKind.expense,
    CaptureType.income => CandidateKind.income,
    CaptureType.water => CandidateKind.water,
    CaptureType.sleep => CandidateKind.sleep,
    CaptureType.caffeine => CandidateKind.caffeine,
    CaptureType.workout => CandidateKind.workout,
    CaptureType.steps => CandidateKind.steps,
    CaptureType.mood => CandidateKind.mood,
    CaptureType.unknown => CandidateKind.unknown,
  };
}

/// Çift yazma kapısı: adayı, zaten yazılmış (onaylı) kayıtlarla karşılaştırır.
/// Kullanıcıya karar bırakır; yalnız aynı kaynak sert engellenir.
DuplicateVerdict checkDuplicate(
  CaptureCandidate candidate,
  Iterable<CaptureCandidate> existing,
) {
  var verdict = DuplicateVerdict.none;
  final ref = candidate.provenance.effectiveRef;
  for (final other in existing) {
    if (identical(other, candidate)) continue; // kendisiyle eşleşmez
    if (other.status != CandidateStatus.confirmed) continue;
    if (ref != null &&
        other.provenance.effectiveRef == ref &&
        other.provenance.source == candidate.provenance.source) {
      return DuplicateVerdict.identicalSource;
    }
    if (other.fingerprint == candidate.fingerprint) {
      verdict = DuplicateVerdict.possibleTwin;
    }
  }
  return verdict;
}

/// Takvim günü: UTC verilen an yerel güne çevrilir (kullanıcının gördüğü gün).
String _ymd(DateTime d) {
  final local = d.isUtc ? d.toLocal() : d;
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

/// Türkçe büyük/küçük harf (İ/I) güvenli küçültme + boşluk sadeleştirme.
String _normalize(String s) => s
    .replaceAll('İ', 'i')
    .replaceAll('I', 'ı')
    .toLowerCase()
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');

/// Gerçekleşen kayıt (ölçüm/finans/fiş) gelecek güne yazılamaz; tarihli belgeler
/// (randevu/fatura/garanti) plandır. [now] yerel takvim gününe indirgenir.
bool futureRecordDate(CandidateKind kind, DateTime day, DateTime now) {
  if (kind.requiresDate) return false;
  final d = DateTime(day.year, day.month, day.day);
  final n = DateTime(now.year, now.month, now.day);
  return d.isAfter(n);
}

/// [CaptureCandidate.amended]: fiş/ölçüm/finans gelecek tarihe taşınamaz.
class FutureRecordDate extends StateError {
  FutureRecordDate() : super('Gerçekleşen kayıt gelecek güne taşınamaz');
}
