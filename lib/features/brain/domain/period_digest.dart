/// LIFE-120a (E21 adım 1): alan + dönem özetinin GİRDİSİ ve kaynak listesi.
///
/// Saf hesap: yazım yok, AI yok, kullanıcı metni yok. Aynı girdi aynı çıktıyı
/// verir (hücre listesinin sırası önemsiz). Kural tabanlı özet metni, AI
/// özeti, "AI üretimi" etiketi, saklama ve rıza denetimi sonraki dilimlerdir
/// (tasarım: scratch/2026-12-15-lifeos-devam/tasarim-life-120-adim1.md).
/// LIFE-120b: taşmayan ortalama, enjekte edilebilir duvar saati ([WallClock])
/// ve önceki dönemle karşılaştırma ([comparePeriodDigests]).
/// LIFE-120c: koşan dönem eş uzunlukta önceki dönemle kıyaslanır
/// ([buildPreviousPeriodDigest]), saat uyumu denetlenir, ortalama farkının
/// durumu ([MeanDeltaStatus]), gün başına toplam ([DayTotal]) ve kaynak
/// listesi sınırı ([capSources]).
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
///
/// Sözleşme (LIFE-120c): dönen değer UTC işaretli olmalıdır; saat uyumu
/// işlev eşitliğiyle (`==`) denetlenir, bu yüzden saat üst düzey bir işlev ya
/// da onun tear-off'u olmalıdır. Her çağrıda yeniden kurulan bir kapanış
/// aynı davranışta olsa da "farklı saat" sayılır (yanlış sonuç değil, ret).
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
/// Hafta ISO'dur (Pazartesi–Pazar); ay takvim ayıdır. Pencere kurulduğu
/// duvar saatini ([clock]) taşır; özet ve kıyas aynı saatle yapılır
/// (LIFE-120c). Eşitlik yalnız tür ve günlerdir; saat uyumu ayrıca denetlenir
/// (bu yüzden pencere ya da özet, saati karışabilecek bir önbellekte anahtar
/// olarak kullanılmamalıdır).
@immutable
class SummaryWindow {
  const SummaryWindow._(this.kind, this.startDay, this.endDay, this.clock);

  /// [anchor]'ın yerel gününü içeren hafta.
  factory SummaryWindow.weekOf(
    DateTime anchor, {
    WallClock clock = systemWallClock,
  }) {
    final a = clock(anchor);
    final start = DateTime.utc(a.year, a.month, a.day - (a.weekday - 1));
    final end = DateTime.utc(start.year, start.month, start.day + 7);
    return SummaryWindow._(SummaryPeriodKind.week, start, end, clock);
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
      clock,
    );
  }

  final SummaryPeriodKind kind;

  /// Pencerenin kurulduğu duvar saati.
  final WallClock clock;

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
      clock,
    ),
    SummaryPeriodKind.month => SummaryWindow._(
      kind,
      DateTime.utc(startDay.year, startDay.month - 1),
      startDay,
      clock,
    ),
  };

  /// [at] (UTC ya da yerel) duvar saatinde pencerede mi. [clock] verilmezse
  /// pencerenin kendi saati.
  bool contains(DateTime at, {WallClock? clock}) {
    final w = (clock ?? this.clock)(at);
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

/// Bir yerel takvim gününün değer toplamı (LIFE-120c). Su gibi türlerde
/// kayıt başına ortalama değil gün toplamı anlamlıdır; hangisinin söyleneceğini
/// metin dilimi seçer.
@immutable
class DayTotal {
  const DayTotal({
    required this.day,
    required this.total,
    required this.valueCount,
  });

  /// Yerel takvim günü, UTC işaretli tarih (saat 00:00).
  final DateTime day;

  /// O günün değerleri toplamı ("olmadı" 0). Sonlu değerlerin toplamı
  /// double sınırını aşarsa ±sonsuzdur (gizlenmez).
  final double total;

  /// O gün hesaba giren değer sayısı.
  final int valueCount;

  @override
  bool operator ==(Object other) =>
      other is DayTotal &&
      other.day == day &&
      other.total == total &&
      other.valueCount == valueCount;

  @override
  int get hashCode => Object.hash(day, total, valueCount);

  @override
  String toString() => 'DayTotal($day, $total, $valueCount)';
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
    required this.dayTotals,
    required this.dailyTotalMean,
  });

  final String kind;

  /// Kayıt sayısı.
  final int count;

  /// Kayıt olan farklı yerel takvim günü sayısı.
  final int days;

  final DateTime first;
  final DateTime last;

  /// Yalnız ölçüm ailesinde hesaba giren kayıt sayısı (E18): sonlu sayısal
  /// `value` ya da açık "olmadı" (`absent: true`, 0 olarak). [mean] kayıt
  /// başınadır; gün başına toplam [dayTotals] ve [dailyTotalMean]'dedir.
  final int valueCount;

  /// [valueCount] içindeki açık "olmadı" kayıtları.
  final int absentCount;

  /// [valueCount] 0 ise null.
  final double? mean;
  final double? min;
  final double? max;

  /// Bu türün kaynakları, (an, id) sırasıyla.
  final List<String> sourceIds;

  /// Değeri olan her yerel gün için toplam, güne göre sıralı (LIFE-120c).
  /// Yalnız değeri olmayan kayıtların günü burada yoktur.
  final List<DayTotal> dayTotals;

  /// [dayTotals] toplamlarının ortalaması (değerli gün başına). Değer yoksa
  /// ya da bir günün toplamı sonlu değilse null.
  final double? dailyTotalMean;

  @override
  bool operator ==(Object other) =>
      other is KindDigest &&
      listEquals(other.dayTotals, dayTotals) &&
      other.dailyTotalMean == dailyTotalMean &&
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
    Object.hashAll(dayTotals),
    dailyTotalMean,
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
    required this.through,
  });

  final LifeDomain domain;
  final SummaryWindow window;

  /// Dönem kesilmişse kesimin duvar saati (dahil; UTC işaretli yerel saat),
  /// dönem bütünse null (LIFE-120c). Koşan dönemde [now]'ın duvar saatidir;
  /// [buildPreviousPeriodDigest]'te önceki dönemde aynı geçen süredir. Dönem
  /// henüz başlamadıysa [SummaryWindow.startDay]'den öncedir (hiç kayıt yok;
  /// böyle bir dönem kıyaslanamaz).
  final DateTime? through;

  /// Dönem bütün değil (koşan ya da eş uzunluğa kesilmiş).
  bool get isPartial => through != null;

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

  /// Kesimden sonraki kayıtlar: [now]'dan sonraki anlar (an bazlı sınır) ve
  /// kesilmiş önceki dönemde [through]'dan sonrakiler.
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
      other.futureExcluded == futureExcluded &&
      other.through == through;

  @override
  int get hashCode => Object.hash(
    domain,
    window,
    sensitiveCategory,
    Object.hashAll(kinds),
    Object.hashAll(sourceIds),
    derivedExcluded,
    futureExcluded,
    through,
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
/// [now]'dan sonraki anlar ve türetilmiş hücreler kaynak olmaz. Yerel takvim
/// [window]'un saatidir; [clock] verilirse aynı saat olmalıdır, değilse
/// [ArgumentError] (LIFE-120c: saat uyumu). Dönem [now]'da bitmediyse
/// [PeriodDigest.through] [now]'ın duvar saatidir (koşan dönem).
PeriodDigest buildPeriodDigest(
  Iterable<Cell> cells, {
  required LifeDomain domain,
  required SummaryWindow window,
  required DateTime now,
  WallClock? clock,
}) {
  if (clock != null && clock != window.clock) {
    throw ArgumentError.value(clock, 'clock', 'pencerenin saatinden farklı');
  }
  final wallNow = window.clock(now);
  return _build(
    cells,
    domain: domain,
    window: window,
    now: now,
    through: wallNow.isBefore(window.endDay) ? wallNow : null,
  );
}

/// Önceki dönemin, [current] ile eş geçen süreye kesilmiş özeti (LIFE-120c).
/// [current] bütünse önceki dönem de bütündür. Koşan dönemde kesim, önceki
/// dönemin başlangıcına aynı duvar saati süresi eklenerek bulunur (hafta: 7
/// gün önce aynı saat; ay: önceki ayın aynı günü ve saati). Bu süre önceki
/// dönemden uzunsa (31 Mart → Şubat) önceki dönemin tamamı alınır.
/// Seçim: koşan hafta tam haftayla kıyaslanınca sayı farkı hep düşüş gösterir;
/// yalnız "kısmi" işareti bunu metne bırakırdı, eş uzunluk ise hesabın kendisini
/// doğru yapar.
/// [current] henüz başlamamış bir dönemse (kesim [SummaryWindow.startDay]'den
/// önce) [ArgumentError]: eş süre eksi olur ve önceki dönemin gerçek verisi
/// sessizce "kesimden sonra" sayılırdı.
/// Bilinen sınır: koşan dönem anla, önceki dönem duvar saatiyle kesilir; geri
/// dönüş günündeki tekrar eden saatte en çok bir saatlik sapma olabilir.
PeriodDigest buildPreviousPeriodDigest(
  Iterable<Cell> cells, {
  required PeriodDigest current,
}) {
  final window = current.window.previous;
  return _build(
    cells,
    domain: current.domain,
    window: window,
    now: null,
    through: _alignedThrough(current),
  );
}

DateTime? _alignedThrough(PeriodDigest current) {
  final t = current.through;
  if (t == null) return null;
  if (t.isBefore(current.window.startDay)) {
    throw ArgumentError.value(
      current.window,
      'current',
      'dönem henüz başlamadı (eş süre yok)',
    );
  }
  final prev = current.window.previous;
  final cut = prev.startDay.add(t.difference(current.window.startDay));
  return cut.isBefore(prev.endDay) ? cut : null;
}

PeriodDigest _build(
  Iterable<Cell> cells, {
  required LifeDomain domain,
  required SummaryWindow window,
  required DateTime? now,
  required DateTime? through,
}) {
  final clock = window.clock;
  // Koşan dönem an ile ([now]) kesilir; önceki dönem duvar saatiyle (önceki
  // dönem [now]'dan öncedir, an sınırı orada açılmaz).
  final bool Function(DateTime at) afterCut = now != null
      ? now.isBefore
      : through != null
      ? (at) => clock(at).isAfter(through)
      : (_) => false;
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
    if (afterCut(c.occurredAt)) {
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
    final totals = _dayTotals(list, clock);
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
        dayTotals: totals,
        dailyTotalMean: _dailyTotalMean(totals),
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
    through: through,
  );
}

/// Değeri olan kayıtların yerel gün başına toplamı, güne göre sıralı.
List<DayTotal> _dayTotals(List<Cell> list, WallClock clock) {
  final sums = <int, double>{};
  final counts = <int, int>{};
  for (final c in list) {
    final v = _finiteValue(c);
    if (v == null) continue;
    final d = _localDay(c.occurredAt, clock);
    sums[d] = (sums[d] ?? 0) + v;
    counts[d] = (counts[d] ?? 0) + 1;
  }
  final days = sums.keys.toList()..sort();
  return List.unmodifiable([
    for (final d in days)
      DayTotal(
        day: DateTime.fromMillisecondsSinceEpoch(
          d * Duration.millisecondsPerDay,
          isUtc: true,
        ),
        total: sums[d]!,
        valueCount: counts[d]!,
      ),
  ]);
}

double? _dailyTotalMean(List<DayTotal> totals) {
  if (totals.isEmpty) return null;
  if (totals.any((t) => !t.total.isFinite)) return null;
  final values = [for (final t in totals) t.total];
  var lo = values.first;
  var hi = values.first;
  for (final v in values) {
    if (v < lo) lo = v;
    if (v > hi) hi = v;
  }
  return _mean(values, lo, hi);
}

/// [KindChange.meanDelta]'nın durumu (LIFE-120c): null'ın iki anlamı ayrışır.
enum MeanDeltaStatus {
  /// Fark var.
  available,

  /// Dönemlerden birinde bu türün değeri yok (karşılaştırılacak bir şey yok).
  missingValues,

  /// İki ortalama da var ama fark sonlu bir sayıyla temsil edilemiyor.
  notRepresentable,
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
    required this.meanDeltaStatus,
  });

  final String kind;
  final int currentCount;
  final int previousCount;
  int get countDelta => currentCount - previousCount;
  final double? currentMean;
  final double? previousMean;

  /// currentMean - previousMean; biri yoksa ya da fark sonlu bir sayıyla
  /// temsil edilemiyorsa (çok büyük zıt işaretli ortalamalar) null; hangisi
  /// olduğu [meanDeltaStatus]'tadır.
  final double? meanDelta;

  final MeanDeltaStatus meanDeltaStatus;

  @override
  bool operator ==(Object other) =>
      other is KindChange &&
      other.kind == kind &&
      other.currentCount == currentCount &&
      other.previousCount == previousCount &&
      other.currentMean == currentMean &&
      other.previousMean == previousMean &&
      other.meanDelta == meanDelta &&
      other.meanDeltaStatus == meanDeltaStatus;

  @override
  int get hashCode => Object.hash(
    kind,
    currentCount,
    previousCount,
    currentMean,
    previousMean,
    meanDelta,
    meanDeltaStatus,
  );
}

/// [current] ile hemen önceki dönem [previous]'u tür bazında karşılaştırır.
/// Türler iki dönemin birleşimidir, ada göre sıralı. [ArgumentError]: farklı
/// alan; [previous] `current.window.previous` değil; pencereler farklı saatle
/// kurulmuş; ya da [previous] [current] ile eş uzunlukta değil (koşan dönem
/// için [buildPreviousPeriodDigest] kullanılır; LIFE-120c).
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
  if (previous.window.clock != current.window.clock) {
    throw ArgumentError.value(previous.window, 'previous', 'farklı saat');
  }
  if (previous.through != _alignedThrough(current)) {
    throw ArgumentError.value(
      previous.through,
      'previous',
      'eş uzunlukta değil (koşan dönem tam dönemle kıyaslanmaz)',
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
        final status = d == null
            ? MeanDeltaStatus.missingValues
            : d.isFinite
            ? MeanDeltaStatus.available
            : MeanDeltaStatus.notRepresentable;
        return KindChange(
          kind: name,
          currentCount: c?.count ?? 0,
          previousCount: p?.count ?? 0,
          currentMean: cm,
          previousMean: pm,
          meanDelta: status == MeanDeltaStatus.available ? d : null,
          meanDeltaStatus: status,
        );
      }(),
  ];
}

/// Sınırlı kaynak listesi (LIFE-120c): sessiz kayıp yok.
@immutable
class CitedSources {
  const CitedSources._(this.ids, this.total);

  /// Atıf yapılan ilk kaynaklar, verilen sırayla (değiştirilemez).
  final List<String> ids;

  /// Sınırdan önceki kaynak sayısı.
  final int total;

  /// Dışarıda kalan kaynak sayısı.
  int get omitted => total - ids.length;

  /// Liste kesildi mi.
  bool get truncated => omitted > 0;
}

/// [ids]'in ilk [max] kaynağı. Sıra korunur ki "[1]..[n]" atıfları bütün
/// listedeki yerleriyle aynı kalsın; seçim (ör. en yeniler) çağıranındır.
/// [max] negatifse [ArgumentError].
CitedSources capSources(List<String> ids, int max) {
  if (max < 0) throw ArgumentError.value(max, 'max', 'negatif');
  return CitedSources._(
    List.unmodifiable(ids.length <= max ? ids : ids.sublist(0, max)),
    ids.length,
  );
}
