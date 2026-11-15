import 'package:lifeos/domain/capture/capture_candidate.dart';

/// LIFE-P0-05 — "Kayıtlarımdan sor": sorgu ve cevap sözleşmesi. Saf Dart;
/// Flutter/data import YOK. Motor LLM ve ağ kullanmaz: cevap yalnız kullanıcının
/// ONAYLADIĞI kayıtlardan gelir, hiçbir tarih/tutar türetilmez.

/// Sorgunun konusu. [finance] ve [health] tanınır ama desteklenmez (P1):
/// motor bunlara dürüstçe "unsupported" der.
enum MemoryTopic {
  bill,
  appointment,
  warranty,
  finance,
  health;

  bool get supported => this == bill || this == appointment || this == warranty;

  CandidateKind? get kind => switch (this) {
    bill => CandidateKind.bill,
    appointment => CandidateKind.appointment,
    warranty => CandidateKind.warranty,
    _ => null,
  };
}

/// Dönem türü. Hepsi yerel takvim günüyle çözülür ([MemoryEngine]).
enum MemoryPeriodKind {
  /// Dönem belirtilmedi: tüm onaylı kayıtlar.
  all,
  today,
  tomorrow,
  thisWeek,
  lastWeek,
  thisMonth,
  lastMonth,

  /// "gelecek/yaklaşan/upcoming": bugün … bugün + [MemoryPeriod.upcomingDays].
  upcoming,

  /// "önümüzdeki N gün": bugün … bugün + N − 1 (N gün).
  nextDays,

  /// "son N gün": bugün − N + 1 … bugün (N gün).
  lastDays,
}

class MemoryPeriod {
  const MemoryPeriod(this.kind, [this.days = 0]);

  final MemoryPeriodKind kind;

  /// Yalnız [MemoryPeriodKind.nextDays]/[MemoryPeriodKind.lastDays].
  final int days;

  static const MemoryPeriod all = MemoryPeriod(MemoryPeriodKind.all);

  /// "yaklaşan" penceresi (gün); Bugün garanti penceresiyle aynı (30).
  static const int upcomingDays = 30;

  /// Parser'ın kabul ettiği en büyük N.
  static const int maxDays = 365;

  @override
  bool operator ==(Object other) =>
      other is MemoryPeriod && other.kind == kind && other.days == days;

  @override
  int get hashCode => Object.hash(kind, days);

  @override
  String toString() => 'MemoryPeriod($kind, $days)';
}

enum MemoryIntent {
  /// Maddeleri listele.
  list,

  /// "var mı / any / is there": varlık.
  exists,

  /// "kaç / how many": madde sayısı.
  count,
}

class MemoryQuery {
  const MemoryQuery({
    required this.topic,
    this.period = MemoryPeriod.all,
    this.intent = MemoryIntent.list,
  });

  final MemoryTopic topic;
  final MemoryPeriod period;
  final MemoryIntent intent;

  @override
  bool operator ==(Object other) =>
      other is MemoryQuery &&
      other.topic == topic &&
      other.period == period &&
      other.intent == intent;

  @override
  int get hashCode => Object.hash(topic, period, intent);

  @override
  String toString() => 'MemoryQuery($topic, $period, $intent)';
}

enum MemoryAnswerStatus {
  /// Aralıkta onaylı kayıt var.
  found,

  /// Bu konu için onaylı kayıt var ama bu aralıkta yok.
  none,

  /// Bu konu için hiç onaylı kayıt yok: "bilmiyorum".
  noRecords,

  /// Konu desteklenmiyor (harcama/gelir/sağlık).
  unsupported,
}

/// Cevabın sınırları (arayüzde l10n ile yazılır).
enum MemoryLimit {
  /// Yalnız kullanıcının onayladığı kayıtlar sayılır.
  onlyConfirmed,

  /// Faturada ödeme durumu tutulmaz (fatura sorgusunda daima).
  billNoPaymentStatus,

  /// Garanti tarihi bitiş tarihi sayılır.
  warrantyDateIsEnd,
}

/// Cevaptaki tek madde: alanlar kayıttan BİREBİR kopyalanır.
class MemoryItem {
  const MemoryItem({
    required this.sourceId,
    required this.kind,
    required this.raw,
    required this.source,
    required this.confirmedAt,
    this.date,
    this.amount,
    this.unit,
  });

  /// Kararlı kaynak kimliği (`TodayPriorityRanker.sourceIdOf`).
  final String sourceId;
  final CandidateKind kind;
  final String raw;
  final DateTime? date;
  final double? amount;
  final String? unit;
  final CaptureSource source;
  final DateTime confirmedAt;
}

class MemoryAnswer {
  const MemoryAnswer({
    required this.query,
    required this.status,
    this.items = const [],
    this.limits = const [],
  });

  final MemoryQuery query;
  final MemoryAnswerStatus status;
  final List<MemoryItem> items;
  final List<MemoryLimit> limits;

  /// Sayım = madde sayısı (başka hiçbir türetilmiş sayı yok).
  int get count => items.length;
}
