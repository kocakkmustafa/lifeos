// SEC-LIFE-02 — nedensellik metin lint'i.
//
// Korelasyon/içgörü bulgusu metinleri nedensellik iddia etmez ("X Y'ye neden
// oldu", "caused", "because of", "yüzünden"...) ve bulgu gözlem aralığı +
// kaynak taşır. Deterministik, ağsız, saf dosya + birim testi.
//
// Kapsam bilinçlidir (yanlış-pozitifi önlemek için): yalnız bulgu/içgörü ARB
// anahtar önekleri [scopePrefixes] taranır. Kalıp tablosu [causalPatterns]
// genişletilebilir: yeni dil/kalıp eklemek için ilgili listeye bir satır
// eklemek yeter; "pozitif kontrol" testi kalıpların gerçekten yakaladığını
// bilinen kötü cümlelerle sabitler.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Bulgu/içgörü metni üreten ARB anahtar önekleri (allow-list; kapsam dışı
/// anahtarlar bilinçli olarak taranmaz — ör. sağlık ipuçları "what is causing
/// stress" gibi öneri metnidir, korelasyon bulgusu değildir).
const scopePrefixes = <String>[
  'brainInsight', // brainInsight*, brainInsights* (cümle, aralık, dipnot)
  'brainCorrelation', // brainCorrelationFootnote
  'brainCrossPatterns', // alanlar-arası örüntü başlığı
  'healthStressCorrelation', // stres korelasyon kartı
  'healthAnalyticsCorrelation', // korelasyon matrisi başlığı
  'weeklyInsight', // haftalık özet gözlem aralığı
  'onboardingAhaExampleInsight', // örnek içgörü cümlesi
  'mentorNoticeBody', // mentör bildirimi gövdesi
  'mentorAnswer', // mentorAnswer* (kaynak/disclaimer dahil)
];

/// Anahtar-bazlı istisna (neden + anahtar). Boş kalması hedeftir.
const exemptKeys = <String, String>{};

/// Dil → nedensellik kalıpları (küçük harf, düz alt-dize ya da kelime-sınırlı).
/// Latin yazılı dillerde kelime sınırı uygulanır; CJK/hi/ar düz alt-dize.
const causalPatterns = <String, List<String>>{
  'en': [
    'caused',
    'causes',
    'because of',
    'due to your',
    'led to',
    'leads to',
    'results in',
    'resulted in',
    'makes you',
    'is why',
    'because',
  ],
  'tr': [
    'neden oldu',
    'neden oluyor',
    'sebep oldu',
    'yüzünden',
    'sebebiyle',
    'nedeniyle',
    'sonucu olarak',
    'yol açtı',
    'yol açıyor',
    'çünkü',
    'neden olur',
    'neden olmuş',
    'neden olmaktadır',
    'yol açar',
  ],
  'de': [
    'verursacht',
    'führt zu',
    'führte zu',
    'aufgrund deines',
    'wegen deines',
    'ist der grund',
    'weil',
    'wegen',
    'deshalb',
  ],
  'fr': [
    'à cause de',
    'provoque',
    'provoqué',
    'entraîne',
    'est dû à',
    "c'est pourquoi",
    'parce que',
  ],
  'es': [
    'debido a tu',
    'a causa de',
    'causa que',
    'causó',
    'provoca',
    'provocó',
    'hace que',
    'se debe a',
    'debido a',
    'porque',
  ],
  'pt': [
    'por causa de',
    'devido ao seu',
    'devido a',
    'causou',
    'causa que',
    'provoca',
    'provocou',
    'leva a',
    'levou a',
    'faz com que',
    'se deve a',
  ],
  'it': [
    'a causa di',
    'a causa del',
    'causato',
    'provoca',
    'provocato',
    'porta a',
    'è dovuto a',
    'perché',
  ],
  'pl': [
    'z powodu',
    'powoduje',
    'spowodował',
    'przez to',
    'dlatego',
    'prowadzi do',
    'doprowadził',
  ],
  'id': [
    'menyebabkan',
    'disebabkan',
    'mengakibatkan',
    'gara-gara',
    'menjadi penyebab',
    'karena',
  ],
  'ja': ['原因', 'のせいで', '引き起こ', 'もたらし', 'ため', 'によって'],
  'ko': ['때문에', '원인', '유발', '초래', '야기'],
  'zh': ['导致', '由于', '因为', '造成', '引起', '致使', '因此', '使得'],
  'ar': ['بسبب', 'يسبب', 'تسبب', 'يؤدي إلى', 'أدى إلى', 'لأن'],
  'hi': ['के कारण', 'की वजह से', 'के चलते', 'कारण बन', 'क्योंकि'],
};

/// Olumsuzlama muafiyeti: bu ifadeler nedensellik DEĞİL, nedenselliğin
/// reddidir ("not because", "neden değildir"...). Taramadan önce metinden
/// çıkarılır. Her girdi aşağıdaki testte belgelenir (gerçek bir muafiyet
/// örneği + muafiyetsiz kalıp yakalanır).
const negationAllow = <String, List<String>>{
  'en': ['not because', 'does not mean', "doesn't mean", 'not a cause'],
  'tr': ['neden değildir', 'neden değil', 'nedeni değil', 'yol açmaz'],
  'de': ['nicht weil', 'bedeutet nicht', 'keine ursache'],
  'fr': ['pas parce que', 'ne signifie pas'],
  'es': ['no porque', 'no significa'],
  'pt': ['não porque', 'não significa'],
  'it': ['non perché', 'non significa'],
  'pl': ['nie dlatego', 'nie oznacza'],
  'id': ['bukan karena', 'tidak berarti'],
  'ja': ['原因ではありません', '原因ではない', 'を意味しません'],
  'ko': ['때문이 아니', '원인이 아니', '의미하지 않'],
  'zh': ['并不意味', '不是因为', '并非因为'],
  'ar': ['ليس لأن', 'لا يعني'],
  'hi': ['इसलिए नहीं कि', 'नहीं है क्योंकि'],
};

// Boşlukla ayrılan alfabeler (kelime sınırı uygulanır); Arapça dahil:
// 'لأن' 'الأنماط' içinde yanlış-pozitif verirdi.
const _latin = {'en', 'tr', 'de', 'fr', 'es', 'pt', 'it', 'pl', 'id', 'ar'};

RegExp _regexFor(String lang, String pattern) {
  final esc = RegExp.escape(pattern);
  if (_latin.contains(lang)) {
    return RegExp(
      '(?<!\\p{L})$esc(?!\\p{L})',
      caseSensitive: false,
      unicode: true,
    );
  }
  return RegExp(esc, unicode: true);
}

/// Metindeki tüm nedensellik kalıp isabetlerini ("dil:kalıp") döndürür.
List<String> causalHits(String lang, String text) {
  var lower = text.toLowerCase();
  for (final n in negationAllow[lang] ?? const <String>[]) {
    lower = lower.replaceAll(n.toLowerCase(), ' ');
  }
  return [
    for (final p in causalPatterns[lang] ?? const <String>[])
      if (_regexFor(lang, p).hasMatch(lower)) '$lang:$p',
  ];
}

/// ARB dosya adından dil kodu: app_pt_BR.arb → pt, app_zh_Hans.arb → zh.
String _langOf(String path) {
  final base = path.split('/').last.replaceAll('.arb', '').substring(4);
  return base.split('_').first;
}

bool _inScope(String key) => scopePrefixes.any(key.startsWith);

Map<String, String> _scopedEntries(File f) {
  final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final e in json.entries)
      if (!e.key.startsWith('@') &&
          e.value is String &&
          _inScope(e.key) &&
          !exemptKeys.containsKey(e.key))
        e.key: e.value as String,
  };
}

Future<void> _addMetric(
  InMemoryBrainRepository repo,
  String kind,
  Map<int, double> dayToValue,
) async {
  for (final e in dayToValue.entries) {
    final at = DateTime(2026, 5, e.key, 21);
    await repo.upsertCell(
      Cell(
        id: '$kind-${e.key}',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.userStated,
        data: {'value': e.value},
      ),
    );
  }
}

void main() {
  final arbFiles =
      Directory('lib/l10n')
          .listSync()
          .whereType<File>()
          .where((f) => RegExp(r'app_[\w]+\.arb$').hasMatch(f.path))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  group('pozitif kontrol — kalıp tablosu bilinen kötü metni yakalar', () {
    const bad = <String, String>{
      'en': 'Your late coffee caused your poor sleep.',
      'tr': 'Kahven yüzünden uykun bozuldu.',
      'de': 'Kaffee verursacht schlechten Schlaf.',
      'fr': 'Le café provoque un mauvais sommeil.',
      'es': 'El café hace que duermas peor.',
      'pt': 'O café causou seu sono ruim.',
      'it': 'Il caffè è dovuto a un sonno peggiore.',
      'pl': 'Kawa powoduje gorszy sen.',
      'id': 'Kopi menyebabkan tidur buruk.',
      'ja': 'コーヒーが原因で睡眠が悪化しました。',
      'ko': '커피 때문에 잠을 못 잤습니다.',
      'zh': '咖啡导致睡眠变差。',
      'ar': 'القهوة بسبب سوء النوم.',
      'hi': 'कॉफ़ी के कारण नींद खराब हुई।',
    };

    test('14 dilin her biri için kötü örnek yakalanır', () {
      expect(bad.keys.toSet(), causalPatterns.keys.toSet());
      for (final e in bad.entries) {
        expect(
          causalHits(e.key, e.value),
          isNotEmpty,
          reason: '${e.key}: "${e.value}" yakalanmalıydı',
        );
      }
    });

    test(
      'yanlış-pozitif: "causation/nedensellik" olumsuzlaması yakalanmaz',
      () {
        expect(
          causalHits(
            'en',
            'Correlation, not causation — a signal worth watching.',
          ),
          isEmpty,
        );
        expect(causalHits('tr', 'Korelasyon, nedensellik değil.'), isEmpty);
        expect(causalHits('id', 'Korelasyon, bukan sebab akibat.'), isEmpty);
        expect(causalHits('zh', '这是相关性，而非因果关系。'), isEmpty);
        expect(causalHits('ja', '相関であり、因果関係ではありません。'), isEmpty);
        expect(causalHits('ko', '인과관계가 아닌 상관관계입니다.'), isEmpty);
        expect(
          causalHits('de', 'Korrelation, keine Ursache — kein Beweis.'),
          isEmpty,
        );
      },
    );

    test(
      'olumsuzlama muafiyeti belgeli: muafiyetli geçer, muafiyetsiz yakalanır',
      () {
        expect(causalHits('en', 'This is not because of your sleep.'), isEmpty);
        expect(causalHits('en', 'A pattern is not a cause.'), isEmpty);
        expect(
          causalHits('en', 'It happened because of your sleep.'),
          isNotEmpty,
        );
        expect(causalHits('tr', 'Uyku bunun nedeni değildir.'), isEmpty);
        expect(causalHits('tr', 'Uyku çünkü azaldı.'), isNotEmpty);
        expect(causalHits('de', 'Das gilt nicht weil du schläfst.'), isEmpty);
        expect(causalHits('de', 'Das gilt weil du schläfst.'), isNotEmpty);
        expect(causalHits('ja', 'これは原因ではありません。'), isEmpty);
        expect(causalHits('ja', 'これが原因です。'), isNotEmpty);
        for (final e in negationAllow.entries) {
          expect(causalPatterns.containsKey(e.key), isTrue);
          expect(e.value, isNotEmpty);
        }
      },
    );
  });

  group('kapsam (allow-list) belgeli', () {
    test('kapsam önekleri en ARB\'de gerçek anahtarlara denk gelir', () {
      final en = _scopedEntries(File('lib/l10n/app_en.arb'));
      for (final p in scopePrefixes) {
        expect(
          en.keys.any((k) => k.startsWith(p)),
          isTrue,
          reason: '$p önekiyle anahtar yok — allow-list bayat',
        );
      }
      // Çekirdek bulgu anahtarları kapsamda olmalı.
      for (final k in [
        'brainInsightSentencePositive',
        'brainInsightSentenceLaggedNegative',
        'brainInsightSentenceLaterPositive',
        'brainInsightSentenceLaterNegative',
        'brainInsightDetailSplitLater',
        'brainInsightNotCausation',
        'brainCorrelationFootnote',
        'brainInsightDetailRange',
      ]) {
        expect(en.containsKey(k), isTrue, reason: '$k kapsam dışı kalmış');
      }
    });

    test('istisna listesi boş (her istisna gerekçe ister)', () {
      expect(exemptKeys, isEmpty);
    });
  });

  group('ARB: bulgu metinleri nedensellik kalıbı içermez', () {
    test('17 ARB dosyası bulundu', () {
      expect(arbFiles.length, 17);
    });

    for (final f in arbFiles) {
      final lang = _langOf(f.path);
      test('${f.path.split('/').last} ($lang)', () {
        expect(causalPatterns.containsKey(lang), isTrue);
        final violations = <String>[];
        for (final e in _scopedEntries(f).entries) {
          for (final hit in causalHits(lang, e.value)) {
            violations.add('${e.key} -> $hit : "${e.value}"');
          }
        }
        expect(violations, isEmpty, reason: violations.join('\n'));
      });
    }
  });

  group('kod içi sabit metin şablonları', () {
    test('pearson notları (tüm dallar) nedensellik kalıbı içermez', () {
      final series = <(List<double>, List<double>)>[
        ([1, 2, 3, 4, 5, 6], [3, 5, 7, 9, 11, 13]), // strong +
        ([1, 2, 3, 4, 5, 6], [17, 14, 11, 8, 5, 2]), // strong -
        ([1, 2, 3, 4, 5, 6], [2, 3, 5, 4, 6, 7]), // candidate / weak
        ([1, 2, 3, 4, 5, 6], [5, 1, 6, 2, 4, 3]), // weak
        ([1, 2, 3, 4], [2, 4, 6, 8]), // yetersiz n
        ([1, 2, 3, 4, 5, 6], [2, 4, 6]), // uzunluk uyumsuz
        ([1, 1, 1, 1, 1, 1], [1, 2, 3, 4, 5, 6]), // sabit seri
      ];
      final notes = <String>{};
      for (final s in series) {
        final r = pearson(s.$1, s.$2);
        notes.add(r.note);
        // Her not "korelasyon ≠ nedensellik" sınırını taşır.
        expect(r.note, contains('korelasyon ≠ nedensellik'));
      }
      expect(notes.length, greaterThanOrEqualTo(4));
      for (final n in notes) {
        expect(causalHits('tr', n), isEmpty, reason: n);
        expect(causalHits('en', n), isEmpty, reason: n);
      }
    });

    test('kod literal\'leri (bitişik/çok satırlı birleştirilmiş) temiz', () {
      const files = [
        'lib/features/brain/domain/correlation_candidate.dart',
        'lib/features/brain/domain/insight_service.dart',
        'lib/features/brain/presentation/insight_text.dart',
        'lib/features/brain/presentation/brain_insights_screen.dart',
        'lib/core/services/memory_facts_service.dart',
        'lib/features/settings/memory_facts_screen.dart',
      ];
      var total = 0;
      for (final path in files) {
        var code = File(path)
            .readAsLinesSync()
            .where((l) => !l.trimLeft().startsWith('//'))
            .join('\n');
        // Bitişik literaller ('a' <boşluk/satır> 'b') tek metne birleştirilir.
        code = code.replaceAll(RegExp(r"'\s+'"), '');
        code = code.replaceAll(RegExp(r'"\s+"'), '');
        final lit1 = RegExp(r"'((?:[^'\\\n]|\\.)*)'");
        final lit2 = RegExp(r'"((?:[^"\\\n]|\\.)*)"');
        for (final m in [...lit1.allMatches(code), ...lit2.allMatches(code)]) {
          final lit = m.group(1)!;
          if (lit.length < 8) continue;
          total++;
          expect(
            [...causalHits('tr', lit), ...causalHits('en', lit)],
            isEmpty,
            reason: '$path "$lit"',
          );
        }
      }
      expect(total, greaterThan(20), reason: 'tarama gerçekten literal buldu');
    });
  });

  group('bulgu çıktısı gözlem aralığı + kaynak taşır', () {
    test('scanV2: aralık, örneklem ve iki kaynak metrik dolu', () async {
      final repo = InMemoryBrainRepository();
      // L2-098: a card needs 14 matched days and a passing level → 20 days.
      await _addMetric(repo, 'sleep', {
        for (var d = 1; d <= 20; d++) d: 5.0 + (d % 5),
      });
      await _addMetric(repo, 'mood', {
        for (var d = 1; d <= 20; d++) d: 3.0 + (d % 5) * 0.8 + (d % 2) * 0.1,
      });

      final scan = await BrainInsightService(repo).scanV2(['sleep', 'mood']);
      expect(scan.insights, isNotEmpty);
      for (final ins in scan.insights) {
        expect(ins.metricA, isNotEmpty);
        expect(ins.metricB, isNotEmpty);
        expect(ins.metricA, isNot(ins.metricB));
        expect(ins.n, greaterThanOrEqualTo(kMinConfidenceDays));
        expect(ins.firstDay, isNotNull);
        expect(ins.lastDay, isNotNull);
        expect(ins.firstDay!.isAfter(ins.lastDay!), isFalse);
        expect(ins.ciLow, isNotNull);
        expect(ins.ciHigh, isNotNull);
        expect(
          [...causalHits('tr', ins.note), ...causalHits('en', ins.note)],
          isEmpty,
          reason: ins.note,
        );
      }
    });

    test('scanV2 gecikmeli (lag>0) bulgu da aralık + kaynak taşır', () async {
      final repo = InMemoryBrainRepository();
      // L2-098: 20 days, so the lagged pair has 19 matched days (≥ 14).
      const a = [
        1.0,
        5.0,
        2.0,
        8.0,
        3.0,
        9.0,
        4.0,
        7.0,
        2.0,
        6.0,
        1.0,
        8.0,
        5.0,
        3.0,
        9.0,
        2.0,
        7.0,
        4.0,
        6.0,
        1.0,
      ];
      await _addMetric(repo, 'caffeine', {
        for (var d = 1; d <= 20; d++) d: a[d - 1],
      });
      await _addMetric(repo, 'energy', {
        for (var d = 2; d <= 20; d++) d: a[d - 2] * 2 + (d % 2) * 0.1,
      });
      final scan = await BrainInsightService(
        repo,
      ).scanV2(['caffeine', 'energy']);
      final lagged = scan.insights.where((i) => i.lagDays > 0).toList();
      expect(lagged, isNotEmpty);
      for (final ins in lagged) {
        expect(ins.firstDay, isNotNull);
        expect(ins.lastDay, isNotNull);
        expect(ins.metricA, isNotEmpty);
        expect(ins.metricB, isNotEmpty);
      }
    });

    test(
      'scan (v1): çıktı iki kaynak metrik ve nedensellik içermeyen not',
      () async {
        final repo = InMemoryBrainRepository();
        await _addMetric(repo, 'steps', {
          for (var d = 1; d <= 8; d++) d: d * 1000.0,
        });
        await _addMetric(repo, 'weight', {
          for (var d = 1; d <= 8; d++) d: 80.0 - d,
        });
        final res = await BrainInsightService(repo).scan(['steps', 'weight']);
        expect(res, isNotEmpty);
        for (final ins in res) {
          expect(ins.metricA, 'steps');
          expect(ins.metricB, 'weight');
          expect(ins.n, 8);
          expect(causalHits('tr', ins.note), isEmpty, reason: ins.note);
        }
      },
    );

    test('her yerelde cümle iki kaynak etiketini taşır, aralık/örneklem '
        'şablonları {start}/{end}/{n} yer tutucusunu içerir', () async {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = await AppLocalizations.delegate.load(locale);
        final la = insightLabelFor(l10n, 'sleep');
        final lb = insightLabelFor(l10n, 'mood');
        for (final lag in [0, 1, 2, 7]) {
          for (final pos in [true, false]) {
            final s = insightSentenceFor(
              l10n,
              a: 'sleep',
              b: 'mood',
              lagDays: lag,
              positive: pos,
            );
            expect(s, contains(la), reason: '$locale lag=$lag');
            expect(s, contains(lb), reason: '$locale lag=$lag');
            if (lag >= 2) {
              expect(s, contains('$lag'), reason: '$locale lag=$lag "$s"');
              expect(s, isNot(contains('{days')), reason: '$locale "$s"');
            }
            final lang = locale.languageCode;
            expect(causalHits(lang, s), isEmpty, reason: '$locale "$s"');
          }
        }
        final range = l10n.brainInsightDetailRange('2026-05-01', '2026-05-12');
        expect(range, contains('2026-05-01'), reason: '$locale');
        expect(range, contains('2026-05-12'), reason: '$locale');
        final stats = l10n.brainInsightDetailStats(12, '0.80');
        expect(stats, contains('12'), reason: '$locale');
        expect(l10n.brainInsightNotCausation, isNotEmpty);
      }
    });
  });
}

// Widget bağlamı gerekmez; WidgetsFlutterBinding yalnız l10n yüklemesi içindir.
// ignore: unused_element
void _ensureBinding() => WidgetsFlutterBinding.ensureInitialized();
