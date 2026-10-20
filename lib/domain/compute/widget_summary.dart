/// Context-free copy sent to the native home-screen widget.
/// This pure Dart domain module does not import Flutter/AppLocalizations.
/// Locale selection (stored override/device) belongs to the service caller.
library;

typedef _WidgetCopy = ({String summary, String empty});

const Map<String, _WidgetCopy> _widgetCopy = {
  'tr': (
    summary: 'Bugün {done}/{planned} rutin',
    empty: 'Bugün planlı rutin yok',
  ),
  'en': (
    summary: 'Today {done}/{planned} routines',
    empty: 'No routines planned today',
  ),
  'es-419': (
    summary: 'Hoy {done}/{planned} rutinas',
    empty: 'No hay rutinas planeadas para hoy',
  ),
  'pt-BR': (
    summary: 'Hoje {done}/{planned} rotinas',
    empty: 'Nenhuma rotina planejada hoje',
  ),
  'de': (
    summary: 'Heute {done}/{planned} Routinen',
    empty: 'Heute keine Routinen geplant',
  ),
  'fr': (
    summary: 'Aujourd’hui {done}/{planned} routines',
    empty: 'Aucune routine prévue aujourd’hui',
  ),
  'ja': (
    summary: '今日のルーティン {done}/{planned}',
    empty: '今日のルーティンの予定はありません',
  ),
  'ar': (
    summary: 'روتينات اليوم {done}/{planned}',
    empty: 'لا توجد روتينات مخططة اليوم',
  ),
};

/// Normalize the approved variants without introducing a Flutter dependency.
/// Bare/device Spanish and Portuguese use the shipped es-419 and pt-BR copy.
String _widgetTag(String localeCode) =>
    switch (localeCode.replaceAll('_', '-').split('-').first.toLowerCase()) {
      'tr' => 'tr',
      'es' => 'es-419',
      'pt' => 'pt-BR',
      'de' => 'de',
      'fr' => 'fr',
      'ja' => 'ja',
      'ar' => 'ar',
      _ => 'en',
    };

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
