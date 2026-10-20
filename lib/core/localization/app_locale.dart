import 'package:flutter/widgets.dart';

/// The approved UI variants. A device's Spanish or Portuguese dialect uses
/// the shipped es-419 or pt-BR variant, without losing the region in Intl.
class AppLocale {
  const AppLocale._();

  static const supported = <Locale>[
    Locale('tr'),
    Locale('en'),
    Locale('es', '419'),
    Locale('pt', 'BR'),
    Locale('de'),
    Locale('fr'),
    Locale('ja'),
    Locale('ar'),
    Locale('it'),
    Locale('ko'),
    Locale('id'),
    Locale('pl'),
    Locale('hi'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  static const names = <String, String>{
    'tr': 'Türkçe',
    'en': 'English',
    'es-419': 'Español (Latinoamérica)',
    'pt-BR': 'Português (Brasil)',
    'de': 'Deutsch',
    'fr': 'Français',
    'ja': '日本語',
    'ar': 'العربية',
    'it': 'Italiano',
    'ko': '한국어',
    'id': 'Bahasa Indonesia',
    'pl': 'Polski',
    'hi': 'हिन्दी',
    'zh-Hans': '简体中文',
  };

  static Locale? fromStoredTag(Object? tag) {
    if (tag is! String) return null;
    final normalized = tag.replaceAll('_', '-').toLowerCase();
    for (final locale in supported) {
      if (locale.toLanguageTag().toLowerCase() == normalized) return locale;
    }
    return null;
  }

  static Locale? variantFor(Locale locale) {
    if (locale.languageCode == 'zh') {
      final script = locale.scriptCode?.toLowerCase();
      final country = locale.countryCode?.toUpperCase();
      // Only Simplified Chinese is a product variant. A Traditional preference
      // must not accidentally be advertised as a shipped Traditional catalog.
      if (script == 'hant' ||
          (script == null && const {'TW', 'HK', 'MO'}.contains(country))) {
        return null;
      }
      if (script != null && script != 'hans') return null;
      return const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
    }
    return switch (locale.languageCode) {
      'tr' => const Locale('tr'),
      'en' => const Locale('en'),
      'es' => const Locale('es', '419'),
      'pt' => const Locale('pt', 'BR'),
      'de' => const Locale('de'),
      'fr' => const Locale('fr'),
      'ja' => const Locale('ja'),
      'ar' => const Locale('ar'),
      'it' => const Locale('it'),
      'ko' => const Locale('ko'),
      'id' => const Locale('id'),
      'pl' => const Locale('pl'),
      'hi' => const Locale('hi'),
      _ => null,
    };
  }

  static Locale resolve(List<Locale>? preferred, Iterable<Locale> available) {
    final shipped = {
      for (final locale in available) locale.toLanguageTag(): locale,
    };
    for (final locale in preferred ?? const <Locale>[]) {
      final tag = variantFor(locale)?.toLanguageTag();
      if (shipped.containsKey(tag)) return shipped[tag]!;
    }
    return shipped['en'] ?? available.first;
  }

  static String tagOf(Locale locale) =>
      (variantFor(locale) ?? const Locale('en')).toLanguageTag();
}
