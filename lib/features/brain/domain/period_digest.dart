/// LIFE-120a (E21 adım 1): alan + dönem özetinin GİRDİSİ ve kaynak listesi.
///
/// Saf hesap: yazım yok, AI yok, kullanıcı metni yok. Aynı girdi aynı çıktıyı
/// verir (hücre listesinin sırası önemsiz). Kural tabanlı özet metni, AI
/// özeti, "AI üretimi" etiketi, saklama ve rıza denetimi sonraki dilimlerdir
/// (tasarım: scratch/2026-12-15-lifeos-devam/tasarim-life-120-adim1.md).
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart'
    show sensitiveOfDomain;

/// Özet dönemi türü.
enum SummaryPeriodKind { week, month }

/// Yerel takvim günüyle yarı açık pencere: [start] dahil, [end] hariç.
/// Hafta ISO'dur (Pazartesi–Pazar); ay takvim ayıdır.
@immutable
class SummaryWindow {
  const SummaryWindow._(this.kind, this.start, this.end);

  /// [anchor]'ın yerel gününü içeren hafta.
  factory SummaryWindow.weekOf(DateTime anchor) {
    final a = anchor.toLocal();
    final start = DateTime(a.year, a.month, a.day - (a.weekday - 1));
    final end = DateTime(start.year, start.month, start.day + 7);
    return SummaryWindow._(SummaryPeriodKind.week, start, end);
  }

  /// [anchor]'ın yerel gününü içeren takvim ayı.
  factory SummaryWindow.monthOf(DateTime anchor) {
    final a = anchor.toLocal();
    return SummaryWindow._(
      SummaryPeriodKind.month,
      DateTime(a.year, a.month),
      DateTime(a.year, a.month + 1),
    );
  }

  final SummaryPeriodKind kind;

  /// Yerel gece yarısı, dahil.
  final DateTime start;

  /// Yerel gece yarısı, hariç.
  final DateTime end;

  /// [at] (UTC ya da yerel) yerel saatte pencerede mi.
  bool contains(DateTime at) {
    final l = at.toLocal();
    return !l.isBefore(start) && l.isBefore(end);
  }

  @override
  bool operator ==(Object other) =>
      other is SummaryWindow &&
      other.kind == kind &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(kind, start, end);

  @override
  String toString() => 'SummaryWindow($kind, $start..$end)';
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

int _localDay(DateTime at) {
  final l = at.toLocal();
  return DateTime.utc(l.year, l.month, l.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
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
/// [now]'dan sonraki anlar ve türetilmiş hücreler kaynak olmaz.
PeriodDigest buildPeriodDigest(
  Iterable<Cell> cells, {
  required LifeDomain domain,
  required SummaryWindow window,
  required DateTime now,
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
    if (c.domain != domain || !window.contains(c.occurredAt)) continue;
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
      var sum = 0.0;
      lo = values.first;
      hi = values.first;
      for (final v in values) {
        sum += v;
        if (v < lo!) lo = v;
        if (v > hi!) hi = v;
      }
      mean = sum / values.length;
    }
    kinds.add(
      KindDigest(
        kind: k,
        count: list.length,
        days: {for (final c in list) _localDay(c.occurredAt)}.length,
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
