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
    this.unlinkedPairs = const [],
  });

  /// Soruda geçen ve kaydı olan metrikler.
  final List<MentorMetricSummary> metrics;

  /// Eşleşen metriklere dokunan içgörüler.
  final List<CrossMetricInsight> insights;

  /// Yanıtın dayandığı farklı kayıt günü sayısı.
  final int sourceDays;

  /// Eşleşme yoksa: kaydı olan metrikler (en çok kayıtlıdan aza).
  final List<String> available;

  /// Soruda birlikte geçen ama aralarında içgörü olmayan metrik çiftleri
  /// ("uyku ruh halimi etkiliyor mu?" → bağ yoksa bunu açıkça söyler).
  final List<(String, String)> unlinkedPairs;

  bool get understood => metrics.isNotEmpty;
}

const int kMentorRecentDays = 7;
const int kMentorBaselineDays = 30;

/// Kanonik türler için TR/EN eş anlamlılar ve çekim kökleri (normalize
/// edilmiş biçimde). `*` ile biten kök sözcük başında eşleşir ("uyu*" ~
/// "uyudum"); boşluk içeren ifade metin içinde, diğerleri tam sözcük olarak
/// aranır. Kullanıcının kendi tür adları [answerFromRecords]'un `termsFor`
/// listesinden gelir.
const Map<String, List<String>> kMentorTermStems = {
  'sleep': ['sleep*', 'slept', 'uyku*', 'uyu*'],
  'mood': ['mood*', 'feel*', 'ruh hal*', 'moral*', 'keyif*', 'hissed*'],
  'water': ['water', 'su', 'suyu', 'sivi*'],
  'steps': ['step*', 'walk*', 'adim*', 'yuru*'],
  'workout': [
    'workout*',
    'exercis*',
    'gym',
    'egzersiz*',
    'antrenman*',
    'spor*',
  ],
  'weight': ['weight', 'weigh*', 'kilo*', 'agirlig*', 'agirlik*'],
  'caffeine': ['caffeine', 'coffee*', 'kafein*', 'kahve*'],
  'screen_time': ['screen*', 'ekran*'],
  'meditation': ['meditat*', 'meditasyon*'],
  'reading': ['reading', 'read', 'book*', 'okuma*', 'okudu*', 'kitap*'],
  'gratitude': ['gratitude', 'grateful', 'thankful', 'sukran*'],
  'energy': ['energy', 'energetic', 'enerji*'],
};

final RegExp _wordSplit = RegExp(r'[\s\p{P}\p{S}]+', unicode: true);

/// [term] sorunun normalize biçiminde geçiyor mu? Kısa adlar (≤3 harf,
/// "su") yalnız tam sözcük olarak eşleşir: "uykusuz" suyu çağırmaz.
bool _mentions(String q, List<String> words, String term) {
  if (term.endsWith('*')) {
    final stem = term.substring(0, term.length - 1);
    if (stem.contains(' ')) return q.contains(stem);
    return stem.length >= 2 && words.any((w) => w.startsWith(stem));
  }
  if (term.contains(' ')) return q.contains(term);
  if (term.length <= 3) return words.contains(term);
  return q.contains(term);
}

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
  final words = q.split(_wordSplit).where((w) => w.isNotEmpty).toList();
  final matched = <String>[
    for (final kind in byKindDay.keys)
      if (byKindDay[kind]!.isNotEmpty &&
              [kind.replaceAll('_', ' '), ...?termsFor[kind]]
                  .map(normalizeMentorText)
                  .any((t) => t.length >= 2 && _mentions(q, words, t)) ||
          byKindDay[kind]!.isNotEmpty &&
              (kMentorTermStems[kind] ?? const <String>[]).any(
                (t) => _mentions(q, words, t),
              ))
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
  // İki ya da daha çok metrik birlikte soruluyorsa soru bir ilişkiyi
  // soruyor: önce o çifti bağlayan içgörüler, bağ olmayan çiftler ayrıca.
  bool links(CrossMetricInsight i, String a, String b) =>
      (i.metricA == a && i.metricB == b) || (i.metricA == b && i.metricB == a);
  final pairs = <(String, String)>[
    for (var x = 0; x < matched.length; x++)
      for (var y = x + 1; y < matched.length; y++) (matched[x], matched[y]),
  ];
  final pairInsights = [
    for (final i in insights)
      if (pairs.any((p) => links(i, p.$1, p.$2))) i,
  ];
  final related = pairs.isEmpty
      ? [
          for (final i in insights)
            if (matched.contains(i.metricA) || matched.contains(i.metricB)) i,
        ]
      : pairInsights;
  return MentorAnswer(
    metrics: summaries,
    insights: related,
    sourceDays: usedDays.length,
    available: const [],
    unlinkedPairs: [
      for (final p in pairs)
        if (!insights.any((i) => links(i, p.$1, p.$2))) p,
    ],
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
