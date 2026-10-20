/// Context-free copy sent to the native home-screen widget.
/// This pure Dart domain module does not import Flutter/AppLocalizations.
/// Locale selection (stored override/device) belongs to the service caller.
library;

typedef _WidgetCopy = ({String summary, String empty});

const Map<String, _WidgetCopy> _widgetCopy = {
  "tr": (
    summary: "Bugün {done}/{planned} rutin",
    empty: "Bugün planlı rutin yok",
  ),
  "en": (
    summary: "Today {done}/{planned} routines",
    empty: "No routines planned today",
  ),
  "es-419": (
    summary: "Hoy {done}/{planned} rutinas",
    empty: "No hay rutinas planeadas para hoy",
  ),
  "pt-BR": (
    summary: "Hoje {done}/{planned} rotinas",
    empty: "Nenhuma rotina planejada hoje",
  ),
  "de": (
    summary: "Heute {done}/{planned} Routinen",
    empty: "Heute keine Routinen geplant",
  ),
  "fr": (
    summary: "Aujourd’hui {done}/{planned} routines",
    empty: "Aucune routine prévue aujourd’hui",
  ),
  "ja": (
    summary: "今日のルーティン {done}/{planned}",
    empty: "今日のルーティンの予定はありません",
  ),
  "ar": (
    summary: "روتينات اليوم {done}/{planned}",
    empty: "لا توجد روتينات مخططة اليوم",
  ),
  "it": (
    summary: "Oggi {done}/{planned} routine",
    empty: "Nessuna routine prevista oggi",
  ),
  "ko": (
    summary: "오늘 루틴 {done}/{planned}개",
    empty: "오늘 계획된 루틴이 없습니다",
  ),
  "id": (
    summary: "Hari ini {done}/{planned} rutinitas",
    empty: "Tidak ada rutinitas direncanakan hari ini",
  ),
  "pl": (
    summary: "Dzisiaj {done}/{planned} rutyn",
    empty: "Na dziś nie zaplanowano rutyn",
  ),
  "hi": (
    summary: "आज {done}/{planned} दिनचर्याएँ",
    empty: "आज कोई दिनचर्या तय नहीं है",
  ),
  "zh-Hans": (
    summary: "今日例行事项 {done}/{planned}",
    empty: "今天没有计划中的例行事项",
  ),
};

final _widgetLocaleShape = RegExp(r'^[a-zA-Z]{2,8}(?:-[a-zA-Z0-9]{1,8})*$');
final _widgetScriptPart = RegExp(r'^[a-z]{4}$');
final _widgetRegionPart = RegExp(r'^(?:[a-z]{2}|[0-9]{3})$');

/// Pure-Dart counterpart of AppLocale.variantFor for a single caller-supplied
/// tag. This chooses copy only; it does not refresh a saved native snapshot.
/// Only Simplified Chinese is shipped. Bare zh defaults to that variant;
/// Traditional preferences or an unknown explicit script fall back to English.
String _widgetTag(String localeCode) {
  final tag = localeCode.trim().replaceAll('_', '-');
  if (!_widgetLocaleShape.hasMatch(tag)) return 'en';
  final parts = tag.toLowerCase().split('-');
  final language = parts.first;
  if (language == 'zh') {
    String? script;
    String? country;
    for (final part in parts.skip(1)) {
      if (part.length == 1) break; // BCP47 extension, not a script/region.
      if (_widgetScriptPart.hasMatch(part)) {
        if (script != null) return 'en';
        script = part;
      } else if (_widgetRegionPart.hasMatch(part)) {
        if (country != null) return 'en';
        country = part;
      }
    }
    if (script == 'hant' ||
        (script == null && const {'tw', 'hk', 'mo'}.contains(country))) {
      return 'en';
    }
    if (script != null && script != 'hans') return 'en';
    return 'zh-Hans';
  }
  return switch (language) {
    "tr"=> "tr",
    "en"=> "en",
    "es"=> "es-419",
    "pt"=> "pt-BR",
    "de"=> "de",
    "fr"=> "fr",
    "ja"=> "ja",
    "ar"=> "ar",
    "it"=> "it",
    "ko"=> "ko",
    "id"=> "id",
    "pl"=> "pl",
    "hi"=> "hi",
    _ => 'en',
  };
}

/// [done]/[planned] keep the existing numeric representation. [localeCode]
/// accepts a language code or BCP47/underscore tag supplied by the caller.
String widgetSummaryLine({
  required int done,
  required int planned,
  required String localeCode,
}) => _widgetCopy[_widgetTag(localeCode)]!.summary
    .replaceAll('{done}', done.toString())
    .replaceAll('{planned}', planned.toString());

/// Copy only: native rendering and widget timeline acceptance are separate.
String widgetEmptyLine(String localeCode) =>
    _widgetCopy[_widgetTag(localeCode)]!.empty;
