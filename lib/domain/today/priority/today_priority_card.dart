import 'package:lifeos/domain/capture/capture_candidate.dart';

/// LIFE-P0-04 — "neden şimdi" gerekçesinin YAPISAL kodu. Metin domain'de
/// üretilmez; arayüz bu kodu ve [TodayPriorityReason.days] değerini l10n ile
/// cümleye çevirir.
enum TodayPriorityReasonCode {
  /// Fatura/randevu tarihi geçti ([TodayPriorityReason.days] = kaç gün önce).
  overdue,
  dueToday,
  dueTomorrow,

  /// [TodayPriorityReason.days] gün sonra.
  dueInDays,
  warrantyEndsToday,
  warrantyEndsTomorrow,
  warrantyEndsInDays,
}

class TodayPriorityReason {
  const TodayPriorityReason(this.code, {this.days = 0});

  final TodayPriorityReasonCode code;

  /// Gün sayısı (her zaman >= 0): gecikmede "kaç gün geçti", yaklaşanda "kaç
  /// gün kaldı"; bugün/yarın için 0/1.
  final int days;

  @override
  bool operator ==(Object other) =>
      other is TodayPriorityReason && other.code == code && other.days == days;

  @override
  int get hashCode => Object.hash(code, days);
}

/// Bugün ekranındaki tek bir öncelik kartı: sıra, gerekçe ve kaynak.
class TodayPriorityCard {
  const TodayPriorityCard({
    required this.sourceId,
    required this.kind,
    required this.reason,
    required this.score,
    required this.dayOffset,
    required this.candidate,
  });

  /// Kaynak kaydın kararlı kimliği: aynı onaylı aday her çalıştırmada aynı
  /// kimliği alır (kaynak + başvuru/oluşturma anı + içerik parmak izi).
  final String sourceId;
  final CandidateKind kind;
  final TodayPriorityReason reason;

  /// Sıralama puanı (büyük = önce). Tam sayı; kayan nokta farkı yok.
  final int score;

  /// Takvim günü farkı: negatif = gecikmiş, 0 = bugün, pozitif = ilerisi.
  final int dayOffset;

  /// Dokununca açılan kaynak ayrıntısının verisi (ham metin, tür, tarih,
  /// kaynak, onay zamanı hep buradan okunur).
  final CaptureCandidate candidate;

  DateTime? get date => candidate.date;
}
