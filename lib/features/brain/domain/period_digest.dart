/// LIFE-120a (E21 adım 1): alan + dönem özetinin GİRDİSİ ve kaynak listesi.
///
/// Saf hesap: yazım yok, AI yok, kullanıcı metni yok. Aynı girdi aynı çıktıyı
/// verir (hücre listesinin sırası önemsiz). Kural tabanlı özet metni, AI
/// özeti, "AI üretimi" etiketi, saklama ve rıza denetimi sonraki dilimlerdir
/// (tasarım: scratch/2026-12-15-lifeos-devam/tasarim-life-120-adim1.md).
/// LIFE-120b: taşmayan ortalama, enjekte edilebilir duvar saati ([WallClock])
/// ve önceki dönemle karşılaştırma ([comparePeriodDigests]).
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart'
    show sensitiveOfDomain;

/// Özet dönemi türü.
enum SummaryPeriodKind { week, month }

/// Bir anı yerel DUVAR SAATİNE çevirir: dönen değer UTC işaretlidir ama
/// alanları (yıl..mikrosaniye) yerel takvim ve saattir. Takvim hesabı bu
/// alanlarla yapılır; böylece saat dilimi enjekte edilebilir ve testler ortamın
/// saat diliminden (CI'da TZ=UTC) bağımsız olarak ayırt edicidir (LIFE-120b).
typedef WallClock = DateTime Function(DateTime at);

/// Varsayılan duvar saati: cihazın saat dilimi (`toLocal()`).
DateTime systemWallClock(DateTime at) {
  final l = at.toLocal();
  return DateTime.utc(
    l.year,
    l.month,
    l.day,
    l.hour,
    l.minute,
    l.second,
    l.millisecond,
    l.microsecond,
  );
}

/// Yerel takvim günüyle yarı açık pencere: [startDay] dahil, [endDay] hariç.
/// Hafta ISO'dur (Pazartesi–Pazar); ay takvim ayıdır.
@immutable
class SummaryWindow {
  const SummaryWindow._(this.kind, this.startDay, this.endDay);

  /// [anchor]'ın yerel gününü içeren hafta.
  factory SummaryWindow.weekOf(
    DateTime anchor, {
    WallClock clock = systemWallClock,
  }) {
    final a = clock(anchor);
    final start = DateTime.utc(a.year, a.month, a.day - (a.weekday - 1));
    final end = DateTime.utc(start.year, start.month, start.day + 7);
    return SummaryWindow._(SummaryPeriodKind.week, start, end);
  }

  /// [anchor]'ın yerel gününü içeren takvim ayı.
  factory SummaryWindow.monthOf(
    DateTime anchor, {
    WallClock clock = systemWallClock,
  }) {
    final a = clock(anchor);
    return SummaryWindow._(
      SummaryPeriodKind.month,
      DateTime.utc(a.year, a.month),
      DateTime.utc(a.year, a.month + 1),
    );
  }

  final SummaryPeriodKind kind;

  /// İlk yerel takvim günü (dahil), UTC işaretli tarih olarak (saat 00:00).
  final DateTime startDay;

  /// Pencereden sonraki ilk yerel takvim günü (hariç), aynı biçimde.
  final DateTime endDay;

  /// [startDay]'in cihaz saat dilimindeki gece yarısı (kolaylık).
  DateTime get start => DateTime(startDay.year, startDay.month, startDay.day);

  /// [endDay]'in cihaz saat dilimindeki gece yarısı (kolaylık).
  DateTime get end => DateTime(endDay.year, endDay.month, endDay.day);

  /// Hemen önceki aynı türden dönem (önceki hafta ya da önceki takvim ayı).
  SummaryWindow get previous => switch (kind) {
    SummaryPeriodKind.week => SummaryWindow._(
      kind,
      DateTime.utc(startDay.year, startDay.month, startDay.day - 7),
      startDay,
    ),
    SummaryPeriodKind.month => SummaryWindow._(
      kind,
      DateTime.utc(startDay.year, startDay.month - 1),
      startDay,
    ),
  };

  /// [at] (UTC ya da yerel) [clock]'un yerel saatinde pencerede mi.
  bool contains(DateTime at, {WallClock clock = systemWallClock}) {
    final w = clock(at);
    return !w.isBefore(startDay) && w.isBefore(endDay);
  }

  @override
  bool operator ==(Object other) =>
      other is SummaryWindow &&
      other.kind == kind &&
      other.startDay == startDay &&
      other.endDay == endDay;

  @override
  int get hashCode => Object.hash(kind, startDay, endDay);

  @override
  String toString() => 'SummaryWindow($kind, $startDay..$endDay)';
}

/// Bir türün dönem içindeki dökümü.
@immutable
class KindDigest {
  const KindDigest({
    required this.kind,
    required this.count,
    required this.days,
    required this.first,
    required this.last,
    required this.valueCount,
    required this.absentCount,
    required this.mean,
    required this.min,
    required this.max,
    required this.sourceIds,
  });

  final String kind;

  /// Kayıt sayısı.
  final int count;

  /// Kayıt olan farklı yerel takvim günü sayısı.
  final int days;

  final DateTime first;
  final DateTime last;

  /// Yalnız ölçüm ailesinde hesaba giren kayıt sayısı (E18): sonlu sayısal
  /// `value` ya da açık "olmadı" (`absent: true`, 0 olarak). Ortalama kayıt
  /// başınadır; gün başına toplam yoktur (kural tabanlı özet dilimi seçer).
  final int valueCount;

  /// [valueCount] içindeki açık "olmadı" kayıtları.
  final int absentCount;

  /// [valueCount] 0 ise null.
  final double? mean;
  final double? min;
  final double? max;

  /// Bu türün kaynakları, (an, id) sırasıyla.
  final List<String> sourceIds;

  @override
  bool operator ==(Object other) =>
      other is KindDigest &&
      other.kind == kind &&
      other.count == count &&
      other.days == days &&
      other.first == first &&
      other.last == last &&
      other.valueCount == valueCount &&
      other.absentCount == absentCount &&
      other.mean == mean &&
      other.min == min &&
      other.max == max &&
      listEquals(other.sourceIds, sourceIds);

  @override
  int get hashCode => Object.hash(
    kind,
    count,
    days,
    first,
    last,
    valueCount,
    absentCount,
    mean,
    min,
    max,
    Object.hashAll(sourceIds),
  );
}

/// Bir alanın bir dönemdeki özet girdisi.
@immutable
class PeriodDigest {
  const PeriodDigest({
    required this.domain,
    required this.window,
    required this.sensitiveCategory,
    required this.kinds,
    required this.sourceIds,
    required this.derivedExcluded,
    required this.futureExcluded,
  });

  final LifeDomain domain;
  final SummaryWindow window;

  /// Alanın hassas kategorisi ('health', 'finance') ya da null. Süzme
  /// yapılmaz: rıza denetimi AI adımındadır (cihazda kullanıcı zaten görür).
  final String? sensitiveCategory;

  /// Tür adına göre sıralı.
  final List<KindDigest> kinds;

  /// Tüm kaynaklar, (an, id) sırasıyla, her id bir kez. Sonraki özet metni
  /// "[1]..[n]" ile bu sıraya atıf yapar.
  final List<String> sourceIds;

  /// Kaynak sayılmayan türetilmiş hücreler (family inference).
  final int derivedExcluded;

  /// [now]'dan sonraki anlı kayıtlar (an bazlı sınır).
  final int futureExcluded;

  bool get isEmpty => sourceIds.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is PeriodDigest &&
      other.domain == domain &&
      other.window == window &&
      other.sensitiveCategory == sensitiveCategory &&
      listEquals(other.kinds, kinds) &&
      listEquals(other.sourceIds, sourceIds) &&
      other.derivedExcluded == derivedExcluded &&
      other.futureExcluded == futureExcluded;

  @override
  int get hashCode => Object.hash(
    domain,
    window,
    sensitiveCategory,
    Object.hashAll(kinds),
    Object.hashAll(sourceIds),
    derivedExcluded,
    futureExcluded,
  );
}

int _compareCells(Cell a, Cell b) {
  final c = a.occurredAt.compareTo(b.occurredAt);
  return c != 0 ? c : a.id.compareTo(b.id);
}

/// Aynı id'nin hangi sürümü kalır: en son kaydedilen; eşitse en son an;
/// eşitse tür, etiket, alan, aile, köken ve yük metni sırası (girdi
/// sırasından bağımsız olsun diye; depo id'yi tekil tutuyorsa hiç açılmaz).
bool _prefer(Cell a, Cell b) {
  var c = a.recordedAt.compareTo(b.recordedAt);
  if (c != 0) return c > 0;
  c = a.occurredAt.compareTo(b.occurredAt);
  if (c != 0) return c > 0;
  c = a.kind.compareTo(b.kind);
  if (c != 0) return c > 0;
  c = a.label.compareTo(b.label);
  if (c != 0) return c > 0;
  c = a.domain.index.compareTo(b.domain.index);
  if (c != 0) return c > 0;
  c = a.family.index.compareTo(b.family.index);
  if (c != 0) return c > 0;
  c = a.provenance.index.compareTo(b.provenance.index);
  if (c != 0) return c > 0;
  return a.data.toString().compareTo(b.data.toString()) > 0;
}

int _localDay(DateTime at, WallClock clock) {
  final w = clock(at);
  return DateTime.utc(w.year, w.month, w.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

/// Taşmayan ortalama (LIFE-120b). Olağan yolda düz toplam / n (sonuç önceki
/// sürümle bit bit aynı; bu yolda kırpma yoktur, sonuç yuvarlamayla [lo, hi]
/// dışına bir ulp kadar düşebilir). Toplam sonlu değilse (çok büyük sonlu
/// değerler) her terim önce n'e bölünür: gerçek Σ v/n ≤ max|v|'dir ama
/// kayan noktada yuvarlama yine taşabilir (ör. [maxFinite ×3] → sonsuz).
/// Bu yüzden sonuç [lo, hi]'ye kırpılır; kırpma yük taşıyıcıdır, sonsuzu da
/// sınıra çeker (gerçek ortalama bu aralıktadır). Sonlu olmayan sonucu "yok"
/// saymak gerçek veriyi gizlerdi; seçilmedi.
double _mean(List<double> values, double lo, double hi) {
  final n = values.length;
  var sum = 0.0;
  for (final v in values) {
    sum += v;
  }
  if (sum.isFinite) return sum / n;
  var scaled = 0.0;
  for (final v in values) {
    scaled += v / n;
  }
  return scaled.clamp(lo, hi);
}

/// E18: sayı → değer, açık "olmadı" (`absent: true`) → 0, yoksa dışarıda.
double? _finiteValue(Cell c) {
  if (c.family != CellFamily.measurement) return null;
  final d = DailyObservation.fromData(c.data).observed;
  return d != null && d.isFinite ? d : null;
}

bool _isAbsent(Cell c) =>
    c.family == CellFamily.measurement &&
    DailyObservation.fromData(c.data) is DidNotHappenDay;

/// [cells] içinden [domain] alanının [window] dönemindeki kayıtlarını toplar.
/// [now]'dan sonraki anlar ve türetilmiş hücreler kaynak olmaz. [clock]
/// pencere üyeliği ve gün sayısı için yerel takvimi verir; [window] aynı
/// saatle kurulmalıdır.
PeriodDigest buildPeriodDigest(
  Iterable<Cell> cells, {
  required LifeDomain domain,
  required SummaryWindow window,
  required DateTime now,
  WallClock clock = systemWallClock,
}) {
  final byId = <String, Cell>{};
  for (final c in cells) {
    final prev = byId[c.id];
    if (prev == null || _prefer(c, prev)) byId[c.id] = c;
  }
  var derived = 0;
  var future = 0;
  final kept = <Cell>[];
  for (final c in byId.values) {
    if (c.domain != domain || !window.contains(c.occurredAt, clock: clock)) {
      continue;
    }
    if (c.family == CellFamily.inference) {
      derived++;
      continue;
    }
    if (c.occurredAt.isAfter(now)) {
      future++;
      continue;
    }
    kept.add(c);
  }
  kept.sort(_compareCells);

  final byKind = <String, List<Cell>>{};
  for (final c in kept) {
    (byKind[c.kind] ??= <Cell>[]).add(c);
  }
  final kindNames = byKind.keys.toList()..sort();
  final kinds = <KindDigest>[];
  for (final k in kindNames) {
    final list = byKind[k]!;
    final values = [for (final c in list) ?_finiteValue(c)];
    double? mean, lo, hi;
    if (values.isNotEmpty) {
      var l = values.first;
      var h = values.first;
      for (final v in values) {
        if (v < l) l = v;
        if (v > h) h = v;
      }
      lo = l;
      hi = h;
      mean = _mean(values, l, h);
    }
    kinds.add(
      KindDigest(
        kind: k,
        count: list.length,
        days: {for (final c in list) _localDay(c.occurredAt, clock)}.length,
        first: list.first.occurredAt,
        last: list.last.occurredAt,
        valueCount: values.length,
        absentCount: list.where(_isAbsent).length,
        mean: mean,
        min: lo,
        max: hi,
        sourceIds: [for (final c in list) c.id],
      ),
    );
  }

  return PeriodDigest(
    domain: domain,
    window: window,
    sensitiveCategory: sensitiveOfDomain(domain),
    kinds: kinds,
    sourceIds: [for (final c in kept) c.id],
    derivedExcluded: derived,
    futureExcluded: future,
  );
}

/// Bir türün önceki döneme göre değişimi (LIFE-120b, kural tabanlı özetin
/// saf girdisi; metin yok). Yüzde yok: sıfır tabanda tanımsızdır ve hangi
/// oranın gösterileceği metin dilimindedir.
@immutable
class KindChange {
  const KindChange({
    required this.kind,
    required this.currentCount,
    required this.previousCount,
    required this.currentMean,
    required this.previousMean,
    required this.meanDelta,
  });

  final String kind;
  final int currentCount;
  final int previousCount;
  int get countDelta => currentCount - previousCount;
  final double? currentMean;
  final double? previousMean;

  /// currentMean - previousMean; biri yoksa ya da fark sonlu bir sayıyla
  /// temsil edilemiyorsa (çok büyük zıt işaretli ortalamalar) null.
  final double? meanDelta;

  @override
  bool operator ==(Object other) =>
      other is KindChange &&
      other.kind == kind &&
      other.currentCount == currentCount &&
      other.previousCount == previousCount &&
      other.currentMean == currentMean &&
      other.previousMean == previousMean &&
      other.meanDelta == meanDelta;

  @override
  int get hashCode => Object.hash(
    kind,
    currentCount,
    previousCount,
    currentMean,
    previousMean,
    meanDelta,
  );
}

/// [current] ile hemen önceki dönem [previous]'u tür bazında karşılaştırır.
/// Türler iki dönemin birleşimidir, ada göre sıralı. [previous] aynı alanın
/// `current.window.previous` dönemi değilse [ArgumentError].
List<KindChange> comparePeriodDigests(
  PeriodDigest current,
  PeriodDigest previous,
) {
  if (previous.domain != current.domain) {
    throw ArgumentError.value(previous.domain, 'previous', 'farklı alan');
  }
  if (previous.window != current.window.previous) {
    throw ArgumentError.value(
      previous.window,
      'previous',
      'önceki dönem değil',
    );
  }
  final cur = {for (final k in current.kinds) k.kind: k};
  final prev = {for (final k in previous.kinds) k.kind: k};
  final names = {...cur.keys, ...prev.keys}.toList()..sort();
  return [
    for (final name in names)
      () {
        final c = cur[name];
        final p = prev[name];
        final cm = c?.mean;
        final pm = p?.mean;
        final d = cm != null && pm != null ? cm - pm : null;
        return KindChange(
          kind: name,
          currentCount: c?.count ?? 0,
          previousCount: p?.count ?? 0,
          currentMean: cm,
          previousMean: pm,
          meanDelta: d != null && d.isFinite ? d : null,
        );
      }(),
  ];
}
