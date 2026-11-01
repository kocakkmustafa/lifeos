// Prepared tests for the actual pure-domain module after root integration.
// Expectations are independent approved source literals, not production-map reads.
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/domain/compute/widget_summary.dart';

void main() {
  const expected = <String, ({String summary, String empty})>{
    "tr": (summary: "Bugün 3/5 rutin", empty: "Bugün planlı rutin yok"),
    "en": (summary: "Today 3/5 routines", empty: "No routines planned today"),
    "es-419": (
      summary: "Hoy 3/5 rutinas",
      empty: "No hay rutinas planeadas para hoy",
    ),
    "pt-BR": (
      summary: "Hoje 3/5 rotinas",
      empty: "Nenhuma rotina planejada hoje",
    ),
    "de": (
      summary: "Heute 3/5 Routinen",
      empty: "Heute keine Routinen geplant",
    ),
    "fr": (
      summary: "Aujourd’hui 3/5 routines",
      empty: "Aucune routine prévue aujourd’hui",
    ),
    "ja": (summary: "今日のルーティン 3/5", empty: "今日のルーティンの予定はありません"),
    "ar": (summary: "روتينات اليوم 3/5", empty: "لا توجد روتينات مخططة اليوم"),
    "it": (summary: "Oggi 3/5 routine", empty: "Nessuna routine prevista oggi"),
    "ko": (summary: "오늘 루틴 3/5개", empty: "오늘 계획된 루틴이 없습니다"),
    "id": (
      summary: "Hari ini 3/5 rutinitas",
      empty: "Tidak ada rutinitas direncanakan hari ini",
    ),
    "pl": (
      summary: "Dzisiaj 3/5 rutyn",
      empty: "Na dziś nie zaplanowano rutyn",
    ),
    "hi": (summary: "आज 3/5 दिनचर्याएँ", empty: "आज कोई दिनचर्या तय नहीं है"),
    "zh-Hans": (summary: "今日例行事项 3/5", empty: "今天没有计划中的例行事项"),
  };
  for (final entry in expected.entries) {
    test('${entry.key}: fresh summary and empty text use approved copy', () {
      expect(
        widgetSummaryLine(done: 3, planned: 5, localeCode: entry.key),
        entry.value.summary,
      );
      expect(widgetEmptyLine(entry.key), entry.value.empty);
    });
  }
  const aliases = <String, String>{
    'tr_TR': 'tr',
    'en-US': 'en',
    'es': 'es-419',
    'ES_mx': 'es-419',
    'pt': 'pt-BR',
    'pt_PT': 'pt-BR',
    'de-DE': 'de',
    'fr_CA': 'fr',
    'ja-JP': 'ja',
    'ar_SA': 'ar',
    'it-IT': 'it',
    'ko_KR': 'ko',
    'id-ID': 'id',
    'pl_PL': 'pl',
    'hi-IN': 'hi',
    'zh': 'zh-Hans',
    'zh_Hans': 'zh-Hans',
    'ZH_hAnS_CN': 'zh-Hans',
    'zh-US': 'zh-Hans',
    'zh-Hans-TW': 'zh-Hans',
    'zh-Hans-HK': 'zh-Hans',
    'zh-Hans-CN-u-nu-hanidec': 'zh-Hans',
  };
  for (final entry in aliases.entries) {
    test('${entry.key}: alias uses ${entry.value} exact copy', () {
      expect(
        widgetSummaryLine(done: 3, planned: 5, localeCode: entry.key),
        expected[entry.value]!.summary,
      );
      expect(widgetEmptyLine(entry.key), expected[entry.value]!.empty);
    });
  }
  for (final tag in [
    'zh-Hant',
    'zh_Hant_CN',
    'zh-TW',
    'zh_HK',
    'zh-MO',
    'zh-Latn-CN',
    'zh-Hans-Hant',
    'xx',
    'unknown',
    '',
    ' ',
    'zh--CN',
    'zh@Hans',
    '_zh_Hans',
    '123',
    'en_US.UTF-8',
  ]) {
    test(
      '$tag: unsupported or malformed uses English, never Simplified by accident',
      () {
        expect(
          widgetSummaryLine(done: 3, planned: 5, localeCode: tag),
          expected['en']!.summary,
        );
        expect(widgetEmptyLine(tag), expected['en']!.empty);
      },
    );
  }
  test('count and payload text contract stays unchanged', () {
    expect(
      widgetSummaryLine(done: 5, planned: 5, localeCode: 'tr'),
      'Bugün 5/5 rutin',
    );
    expect(
      widgetSummaryLine(done: 0, planned: 5, localeCode: 'en'),
      'Today 0/5 routines',
    );
    expect(
      widgetSummaryLine(done: 0, planned: 0, localeCode: 'en'),
      'Today 0/0 routines',
    );
    // Preserve the pure formatter contract; this layer does not clamp numbers.
    expect(
      widgetSummaryLine(done: -1, planned: 5, localeCode: 'en'),
      'Today -1/5 routines',
    );
  });
  const locales = <Locale>[
    Locale('tr'),
    Locale('en'),
    Locale('es', 'MX'),
    Locale('pt', 'PT'),
    Locale('de'),
    Locale('fr'),
    Locale('ja'),
    Locale('ar'),
    Locale('it'),
    Locale('ko'),
    Locale('id'),
    Locale('pl'),
    Locale('hi'),
    Locale('zh'),
    Locale('zh', 'CN'),
    Locale('zh', 'US'),
    Locale('zh', 'TW'),
    Locale('zh', 'HK'),
    Locale('zh', 'MO'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hans',
      countryCode: 'TW',
    ),
    Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hant',
      countryCode: 'CN',
    ),
    Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Latn',
      countryCode: 'CN',
    ),
    Locale('xx'),
  ];
  for (final locale in locales) {
    test(
      '${locale.toLanguageTag()}: actual AppLocale policy agrees with pure formatter',
      () {
        final product = AppLocale.tagOf(locale);
        expect(
          widgetSummaryLine(
            done: 3,
            planned: 5,
            localeCode: locale.toLanguageTag(),
          ),
          expected[product]!.summary,
        );
        expect(
          widgetEmptyLine(locale.toLanguageTag()),
          expected[product]!.empty,
        );
      },
    );
  }
}
