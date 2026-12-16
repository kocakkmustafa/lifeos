/// LIFE-120d: alan + dönem özetinin EKRANA çıkan biçimi (saf hesap).
///
/// [buildPeriodSummary], LIFE-120a..c hesabını ([buildPeriodDigest],
/// [buildPreviousPeriodDigest], [comparePeriodDigests], [capSources]) tek
/// girişte toplar ve ekranın kuralını uygular:
/// - Hassas alan (sağlık, finans) kullanıcının hafıza/içgörü kategori anahtarı
///   ([MemorySensitive]) kapalıyken GÖSTERİLMEZ; hücrelere hiç bakılmaz.
/// - Alanı bilinmeyen (null) metrik gösterilmez. Sınıflama kapalı bir
///   `switch`'tir: yeni bir alan eklenirse derleyici burayı sordurur; "hassas
///   değilse geçir" yardımcısı ([sensitiveOfDomain]) kullanılmaz, çünkü o
///   bilinmeyen alanı da geçirir.
/// Yazım yok, AI yok, ağ yok: sayılar cihazdaki kayıtlardan hesaplanır.
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart'
    show MemorySensitive;
import 'package:lifeos/features/brain/domain/period_digest.dart';

/// Ekranda en çok kaç kaynak kaydı listelenir (gerisi sayıyla söylenir).
const int kPeriodSummaryMaxSources = 20;

/// Ortalama ve ortalama farkı için bir dönemde gereken en az değer sayısı.
/// Tek değerin "ortalaması" o değerin kendisidir; ekran onu ortalama diye
/// sunmaz ve onunla kıyas yapmaz.
const int kPeriodSummaryMinValuesForMean = 2;

/// [domain] alanının dönem özeti ekranda gösterilebilir mi.
/// Bilinmeyen alan (null) hiçbir zaman gösterilmez.
bool periodSummaryAreaVisible(
  LifeDomain? domain,
  Set<String> enabledSensitive,
) => switch (domain) {
  null => false,
  LifeDomain.health => enabledSensitive.contains(MemorySensitive.health),
  LifeDomain.finance => enabledSensitive.contains(MemorySensitive.finance),
  LifeDomain.life || LifeDomain.education || LifeDomain.vehicle => true,
};

/// Seçicide sunulan alanlar, [LifeDomain] sırasıyla.
List<LifeDomain> visiblePeriodSummaryAreas(Set<String> enabledSensitive) => [
  for (final d in LifeDomain.values)
    if (periodSummaryAreaVisible(d, enabledSensitive)) d,
];

/// Özet sonucu.
sealed class PeriodSummary {
  const PeriodSummary();
}

/// Alan gösterilemez (hassas kategori kapalı ya da alan bilinmiyor).
/// Hiçbir sayı ya da kaynak taşımaz.
final class PeriodSummaryHidden extends PeriodSummary {
  const PeriodSummaryHidden();
}

/// Gösterilebilir özet.
@immutable
final class PeriodSummaryReady extends PeriodSummary {
  const PeriodSummaryReady({
    required this.current,
    required this.previous,
    required this.changes,
    required this.cited,
    required this.sources,
    required this.labels,
  });

  /// Koşan (ya da bütün) dönem.
  final PeriodDigest current;

  /// Eş uzunlukta önceki dönem.
  final PeriodDigest previous;

  /// Tür bazında kıyas (iki dönemin birleşimi, ada göre).
  final List<KindChange> changes;

  /// Şimdiki dönemin sınırlı kaynak listesi ([PeriodDigest.sourceIds] sırası).
  final CitedSources cited;

  /// [cited] içindeki id'lerin hücreleri, aynı sırayla.
  final List<Cell> sources;

  /// tür → kayıtta saklanan etiket (kanonik etiketi olmayan türler için).
  final Map<String, String> labels;

  /// Şimdiki dönemde kaynak kayıt yok.
  bool get isEmpty => current.isEmpty;

  /// [kind] türünün şimdiki ve önceki dönem dökümü (yoksa null).
  KindDigest? currentKind(String kind) => _find(current, kind);
  KindDigest? previousKind(String kind) => _find(previous, kind);

  static KindDigest? _find(PeriodDigest d, String kind) {
    for (final k in d.kinds) {
      if (k.kind == kind) return k;
    }
    return null;
  }

  /// [change] için ortalama farkı gösterilebilir mi: iki dönemde de en az
  /// [kPeriodSummaryMinValuesForMean] değer ve temsil edilebilir fark.
  bool meanDeltaShown(KindChange change) =>
      change.meanDeltaStatus == MeanDeltaStatus.available &&
      (currentKind(change.kind)?.valueCount ?? 0) >=
          kPeriodSummaryMinValuesForMean &&
      (previousKind(change.kind)?.valueCount ?? 0) >=
          kPeriodSummaryMinValuesForMean;
}

/// [area] alanının [period] dönemi (şimdiki, [now]'a kadar) ile eş uzunlukta
/// önceki dönemin özeti. Alan gösterilemezse [cells]'e dokunmadan
/// [PeriodSummaryHidden] döner.
PeriodSummary buildPeriodSummary(
  Iterable<Cell> cells, {
  required LifeDomain? area,
  required SummaryPeriodKind period,
  required DateTime now,
  required Set<String> enabledSensitive,
  WallClock clock = systemWallClock,
  int maxSources = kPeriodSummaryMaxSources,
}) {
  if (area == null || !periodSummaryAreaVisible(area, enabledSensitive)) {
    return const PeriodSummaryHidden();
  }
  // Yalnız bu alanın hücreleri; özet hesabı da alanı ayrıca süzer.
  final own = [
    for (final c in cells)
      if (c.domain == area) c,
  ];
  final window = switch (period) {
    SummaryPeriodKind.week => SummaryWindow.weekOf(now, clock: clock),
    SummaryPeriodKind.month => SummaryWindow.monthOf(now, clock: clock),
  };
  final current = buildPeriodDigest(
    own,
    domain: area,
    window: window,
    now: now,
  );
  final previous = buildPreviousPeriodDigest(own, current: current);
  final cited = capSources(current.sourceIds, maxSources);
  // Depo id'yi tekil tutar (upsert). Yine de aynı id iki kez gelirse özet
  // hesabı gibi en son kaydedilen sürüm gösterilir.
  final byId = <String, Cell>{};
  for (final c in own) {
    final p = byId[c.id];
    if (p == null || c.recordedAt.isAfter(p.recordedAt)) byId[c.id] = c;
  }
  final labels = <String, String>{
    for (final c in own)
      if (c.label != c.kind) c.kind: c.label,
  };
  return PeriodSummaryReady(
    current: current,
    previous: previous,
    changes: comparePeriodDigests(current, previous),
    cited: cited,
    sources: [for (final id in cited.ids) ?byId[id]],
    labels: labels,
  );
}
