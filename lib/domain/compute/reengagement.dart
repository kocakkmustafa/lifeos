/// v2 L2.4 — yeniden-aktivasyon zamanlama kuralı (saf Dart).
///
/// Araştırma temeli (research/07, Epstein 2015): uzun aradan dönüş "tekrar
/// logla" baskısıyla değil "geçmişine bak / yansı" davetiyle başlar. Dokunuş
/// tasarımı: HER ZAMAN tek bekleyen bildirim (sabit id ile değiştirilir);
/// kullanıcı loglamayı sürdürdükçe her boot ateşleme anını İLERİ taşır —
/// aktif kullanıcı bu bildirimi hiç görmez. Frekans tavanı (L2.5) bu
/// tasarımdan doğar: aynı anda en fazla 1 bekleyen davet; ateşlendikten
/// sonra bir sonraki en erken +[idle] sonra kurulabilir.
library;

/// Bir sonraki "geçmişine bak" davetinin ateşleme anı.
///
/// - Son log [idle]'dan daha yeni ise → `lastLogDate + idle` (gelecekte).
/// - Son log eski/pasif dönemdeyse (kullanıcı şimdi uygulamayı açtı) →
///   `now + idle` — taze pencere; açılışın kendisi bir dönüş sinyalidir,
///   üstüne hemen bildirim atmak yargılayıcı olur.
/// - Hiç log yoksa da `now + idle` (onboarding zaten ilk değeri veriyor).
DateTime reengagementFireTime({
  required DateTime now,
  DateTime? lastLogDate,
  Duration idle = const Duration(days: 7),
}) {
  if (lastLogDate != null) {
    final candidate = lastLogDate.add(idle);
    if (candidate.isAfter(now)) return candidate;
  }
  return now.add(idle);
}

/// v2 L2.6 — ilk-66-gün penceresi dokunuşu.
///
/// Lally 2010: alışkanlık medyan 66 günde oturur; endüstri verisi en sert
/// bırakma düşüşünü 2-3. haftada gösterir (research/07). Onboarding'den
/// [offset] sonra TEK seferlik, affedici bir "hâlâ buradayız" dokunuşu
/// kurulur. An geçmişse null — eski kullanıcıya bu mesaj hiç atılmaz
/// (geriye dönük "başlangıç" mesajı yollamak samimiyetsiz olur).
DateTime? earlyWindowTouchTime({
  required DateTime now,
  DateTime? onboardingCompletedAt,
  Duration offset = const Duration(days: 14),
}) {
  if (onboardingCompletedAt == null) return null;
  final at = onboardingCompletedAt.add(offset);
  return at.isAfter(now) ? at : null;
}
