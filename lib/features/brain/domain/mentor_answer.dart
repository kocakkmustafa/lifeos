import 'package:lifeos/features/brain/domain/insight_service.dart';

/// FK2 — kayda dayalı mentör yanıtı, çevrimdışı yol. Saf ve deterministik;
/// AI kullanmaz. Soru, kullanıcının kayıtlı metrikleriyle eşleştirilir ve
/// yanıt yalnız onaylı kayıtların günlük değerlerinden kurulur:
/// son [recentDays] günün ortalaması, ondan önceki [baselineDays] günle
/// karşılaştırma, ilgili içgörüler ve kaynak gün sayısı. Eşleşme yoksa
/// yanıt uydurulmaz; kaydı olan alanlar listelenir.
///
/// Gateway canlı olduğunda aynı özet (toplamlar + içgörüler) modele bağlam
/// olarak gider; sayıyı yine bu motor üretir (tasarım §5 "LLM rolü").
class MentorMetricSummary {
  const MentorMetricSummary({
    required this.kind,
    required this.recentMean,
    required this.recentDays,
    required this.baselineMean,
    required this.baselineDays,
  });

  final String kind;
  final double? recentMean;
  final int recentDays;
  final double? baselineMean;
  final int baselineDays;
}

class MentorAnswer {
  const MentorAnswer({
    required this.metrics,
    required this.insights,
    required this.sourceDays,
    required this.available,
  });

  /// Soruda geçen ve kaydı olan metrikler.
  final List<MentorMetricSummary> metrics;

  /// Eşleşen metriklere dokunan içgörüler.
  final List<CrossMetricInsight> insights;

  /// Yanıtın dayandığı farklı kayıt günü sayısı.
  final int sourceDays;

  /// Eşleşme yoksa: kaydı olan metrikler (en çok kayıtlıdan aza).
  final List<String> available;

  bool get understood => metrics.isNotEmpty;
}

const int kMentorRecentDays = 7;
const int kMentorBaselineDays = 30;

/// [byKindDay]: tür → `YYYY-MM-DD` → o günün değeri (onaylı kayıtlar).
/// [termsFor]: tür → soruda aranacak adlar (yerelleştirilmiş etiket, kayıt
/// etiketi, tür adı).
MentorAnswer answerFromRecords(
  String question, {
  required Map<String, Map<String, double>> byKindDay,
  required Map<String, List<String>> termsFor,
  required List<CrossMetricInsight> insights,
  required DateTime today,
}) {
  final q = normalizeMentorText(question);
  final matched = <String>[
    for (final kind in byKindDay.keys)
      if (byKindDay[kind]!.isNotEmpty &&
          [
            kind.replaceAll('_', ' '),
            ...?termsFor[kind],
          ].map(normalizeMentorText).any((t) => t.length >= 2 && q.contains(t)))
        kind,
  ]..sort();

  if (matched.isEmpty) {
    final available =
        byKindDay.keys.where((k) => byKindDay[k]!.isNotEmpty).toList()
          ..sort((a, b) {
            final c = byKindDay[b]!.length.compareTo(byKindDay[a]!.length);
            return c != 0 ? c : a.compareTo(b);
          });
    return MentorAnswer(
      metrics: const [],
      insights: const [],
      sourceDays: 0,
      available: available,
    );
  }

  final day = DateTime(today.year, today.month, today.day);
  String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  final recentKeys = {
    for (var i = 0; i < kMentorRecentDays; i++)
      key(DateTime(day.year, day.month, day.day - i)),
  };
  final baselineKeys = {
    for (
      var i = kMentorRecentDays;
      i < kMentorRecentDays + kMentorBaselineDays;
      i++
    )
      key(DateTime(day.year, day.month, day.day - i)),
  };

  final usedDays = <String>{};
  final summaries = <MentorMetricSummary>[];
  for (final kind in matched) {
    final days = byKindDay[kind]!;
    final recent = [
      for (final k in recentKeys)
        if (days[k] != null) days[k]!,
    ];
    final base = [
      for (final k in baselineKeys)
        if (days[k] != null) days[k]!,
    ];
    usedDays.addAll(
      days.keys.where(
        (k) => recentKeys.contains(k) || baselineKeys.contains(k),
      ),
    );
    double? mean(List<double> xs) =>
        xs.isEmpty ? null : xs.reduce((a, b) => a + b) / xs.length;
    summaries.add(
      MentorMetricSummary(
        kind: kind,
        recentMean: mean(recent),
        recentDays: recent.length,
        baselineMean: mean(base),
        baselineDays: base.length,
      ),
    );
  }
  final related = [
    for (final i in insights)
      if (matched.contains(i.metricA) || matched.contains(i.metricB)) i,
  ];
  return MentorAnswer(
    metrics: summaries,
    insights: related,
    sourceDays: usedDays.length,
    available: const [],
  );
}

/// Büyük/küçük harf ve Türkçe karakter farkını yok sayan karşılaştırma
/// biçimi ("Uykum" ~ "uyku", "Ruh hali" ~ "ruh hâli").
String normalizeMentorText(String s) {
  final lowered = s
      .replaceAll('İ', 'i')
      .replaceAll('I', 'i')
      .toLowerCase()
      .replaceAll('̇', '');
  const map = {
    'ı': 'i',
    'ş': 's',
    'ğ': 'g',
    'ü': 'u',
    'ö': 'o',
    'ç': 'c',
    'â': 'a',
    'î': 'i',
    'û': 'u',
  };
  final b = StringBuffer();
  for (final ch in lowered.split('')) {
    b.write(map[ch] ?? ch);
  }
  return b.toString().trim();
}
