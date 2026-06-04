import 'package:lifeos/features/brain/domain/cell.dart' show Provenance;

/// Mutabakat motoru — LifeOS v2 beyninin imza deterministik motoru.
///
/// Kullanıcı aynı gün bir metriği (su, kalori, adım...) HEM gün içinde sesle/
/// elle HEM akşam Z-raporunda bildirebilir. Amaç: bunları **çift saymadan**
/// tek doğruya indirgemek.
///
/// Kanonik örnek: gün içinde "2L su içtim" (artımlı) + akşam Z-raporu "günü 3L
/// ile tamamladım" (toplam) → sonuç **3L** (üzerine ekleme yok; +1L delta).
///
/// SAF Dart, I/O yok → tam test edilebilir. Gemma SADECE bu motor `needs
/// Confirmation=true` döndürdüğünde (belirsiz serbest-metin) devreye girer.

/// Bir gözlemin niteliği.
enum ObservationKind {
  /// "Toplamda X" — günün kümülatif değeri.
  total,

  /// "X kadar daha" — tek seferlik artış.
  increment,

  /// Belirsiz — temkinli olarak artımlı sayılır.
  unknown,
}

/// Tek bir metriğin, tek bir günkü, tek kaynaktan gelen bir bildirimi.
class MetricObservation {
  final double value;
  final ObservationKind kind;
  final Provenance provenance;
  final DateTime at;

  const MetricObservation({
    required this.value,
    required this.kind,
    required this.provenance,
    required this.at,
  });
}

/// Mutabakat sonucu — geri-alınabilirlik için tam audit izi taşır.
class ReconcileResult {
  /// Uzlaşılan nihai değer.
  final double value;

  /// Belirsizlik var → kullanıcıya sorulmalı (Gemma serbest-metin yardımı).
  final bool needsConfirmation;

  /// İnsan-okur gerekçe (UI'da "neden bu değer" için).
  final String reasoning;

  /// Adım adım audit (debug + geri-alma + şeffaflık).
  final List<String> audit;

  const ReconcileResult({
    required this.value,
    required this.needsConfirmation,
    required this.reasoning,
    required this.audit,
  });
}

/// Survivorship yetkisi: çakışmada yüksek olan kazanır.
/// manuel-onay > API/barkod > ses-çıkarım > deterministik/vizyon.
int _authority(Provenance p) {
  switch (p) {
    case Provenance.userStated:
      return 4;
    case Provenance.apiFetched:
      return 3;
    case Provenance.aiInferred:
      return 2;
    case Provenance.deterministic:
      return 1;
  }
}

/// PURE: aynı gün, aynı (toplanabilir) metriğin birden çok gözlemini çift
/// saymadan tek değere indirger.
///
/// Algoritma (araştırma Track 5'ten, 4 adım):
///   1) zaman-penceresi dedup (60sn içinde birebir aynı = tek olayın çift kaydı)
///   2) toplam vs artımlı ayrımı (unknown → temkinli artımlı)
///   3) yetkili toplam = en yüksek authority, eşitlikte en geç
///   4) toplam < artımlı-toplam ise → ÇAKIŞMA → kullanıcı onayı
ReconcileResult reconcileMetric(List<MetricObservation> input) {
  if (input.isEmpty) {
    return const ReconcileResult(
      value: 0,
      needsConfirmation: false,
      reasoning: 'Gözlem yok.',
      audit: <String>[],
    );
  }

  final audit = <String>[];

  // 1) Temkinli dedup: değer+kind+provenance birebir aynı ve 60sn içinde.
  final sorted = [...input]..sort((a, b) => a.at.compareTo(b.at));
  final obs = <MetricObservation>[];
  for (final o in sorted) {
    final isDup = obs.any((e) =>
        e.value == o.value &&
        e.kind == o.kind &&
        e.provenance == o.provenance &&
        o.at.difference(e.at).abs() < const Duration(seconds: 60));
    if (isDup) {
      audit.add('Yinelenen gözlem elendi: ${o.value} (${o.kind.name}).');
      continue;
    }
    obs.add(o);
  }

  // 2) Toplam vs artımlı.
  final totals =
      obs.where((o) => o.kind == ObservationKind.total).toList();
  final increments =
      obs.where((o) => o.kind != ObservationKind.total).toList();
  final runningSum =
      increments.fold<double>(0, (s, o) => s + o.value);
  if (increments.isNotEmpty) {
    audit.add(
        'Artımlı toplam: $runningSum (${increments.length} giriş).');
  }

  if (totals.isEmpty) {
    return ReconcileResult(
      value: runningSum,
      needsConfirmation: false,
      reasoning:
          'Toplam beyanı yok; artımlı girişler toplandı = $runningSum.',
      audit: audit,
    );
  }

  // 3) Yetkili toplam: en yüksek authority, eşitlikte en geç.
  totals.sort((a, b) {
    final byAuth = _authority(b.provenance).compareTo(_authority(a.provenance));
    return byAuth != 0 ? byAuth : b.at.compareTo(a.at);
  });
  final authTotal = totals.first;
  audit.add(
      'Yetkili toplam: ${authTotal.value} (${authTotal.provenance.name}).');

  // 4) Çakışma: beyan edilen toplam, zaten kaydedilen artımlıdan küçükse şüpheli.
  if (authTotal.value + 1e-9 < runningSum) {
    return ReconcileResult(
      value: authTotal.value,
      needsConfirmation: true,
      reasoning:
          'Beyan edilen toplam (${authTotal.value}) zaten kaydedilen artımlı '
          'toplamdan ($runningSum) küçük — kullanıcı onayı gerekir.',
      audit: audit,
    );
  }

  final delta = authTotal.value - runningSum;
  audit.add(
      'Toplama tamamlandı: artımlı $runningSum → toplam ${authTotal.value} '
      '(+$delta).');
  return ReconcileResult(
    value: authTotal.value,
    needsConfirmation: false,
    reasoning:
        'Toplam beyanı ${authTotal.value} esas alındı; üzerine ekleme '
        'yapılmadı (artımlı $runningSum, +$delta eklendi).',
    audit: audit,
  );
}
