// Integration candidate: copy into test/core/localization after AppLocale is
// installed. Static authoring only; no Dart/Flutter execution was performed.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/localization/app_locale.dart';

void main() {
  test(
    'the shipped locale catalog has eight canonical tags and native names',
    () {
      expect(AppLocale.supported.map((locale) => locale.toLanguageTag()), [
        'tr',
        'en',
        'es-419',
        'pt-BR',
        'de',
        'fr',
        'ja',
        'ar',
      ]);
      expect(AppLocale.names.keys, AppLocale.supported.map(AppLocale.tagOf));
      expect(AppLocale.names.values, everyElement(isNot(isEmpty)));
      expect(AppLocale.supported.toSet(), hasLength(8));
    },
  );

  test(
    'stored canonical tags accept case and legacy underscore separators',
    () {
      const aliases = <String, Locale>{
        'tr': Locale('tr'),
        'EN': Locale('en'),
        'es-419': Locale('es', '419'),
        'ES_419': Locale('es', '419'),
        'pt-BR': Locale('pt', 'BR'),
        'PT_br': Locale('pt', 'BR'),
        'DE': Locale('de'),
        'fr': Locale('fr'),
        'JA': Locale('ja'),
        'ar': Locale('ar'),
      };
      for (final entry in aliases.entries) {
        expect(
          AppLocale.fromStoredTag(entry.key),
          entry.value,
          reason: 'Stored alias ${entry.key} must restore canonically.',
        );
      }
    },
  );

  test(
    'invalid or unshipped stored tags never become an explicit override',
    () {
      for (final tag in <Object?>[
        null,
        42,
        true,
        <String>[],
        '',
        'system',
        ' es-419 ',
        'es',
        'es-ES',
        'pt',
        'pt-PT',
        'en-US',
        'zh-Hans',
      ]) {
        expect(
          AppLocale.fromStoredTag(tag),
          isNull,
          reason: 'Stored tag: $tag',
        );
      }
    },
  );

  test(
    'device variants map only supported languages to their shipped variant',
    () {
      final cases = <Locale, Locale>{
        const Locale('tr', 'TR'): const Locale('tr'),
        const Locale('en', 'GB'): const Locale('en'),
        const Locale('es', 'MX'): const Locale('es', '419'),
        const Locale('pt', 'PT'): const Locale('pt', 'BR'),
        const Locale('de', 'AT'): const Locale('de'),
        const Locale('fr', 'CA'): const Locale('fr'),
        const Locale('ja', 'JP'): const Locale('ja'),
        const Locale('ar', 'EG'): const Locale('ar'),
      };
      for (final entry in cases.entries) {
        expect(AppLocale.variantFor(entry.key), entry.value);
      }
      expect(AppLocale.variantFor(const Locale('zh', 'TW')), isNull);
    },
  );

  test('resolution follows the first supported preferred device language', () {
    expect(
      AppLocale.resolve(const [
        Locale('zh'),
        Locale('pt', 'PT'),
        Locale('fr'),
      ], AppLocale.supported),
      const Locale('pt', 'BR'),
    );
  });

  test(
    'Spanish device regions resolve to the shipped Latin American locale',
    () {
      for (final locale in const [
        Locale('es'),
        Locale('es', 'ES'),
        Locale('es', 'MX'),
      ]) {
        expect(
          AppLocale.resolve([locale], AppLocale.supported),
          const Locale('es', '419'),
        );
      }
    },
  );

  test('Portuguese device regions resolve to the shipped Brazilian locale', () {
    for (final locale in const [
      Locale('pt'),
      Locale('pt', 'PT'),
      Locale('pt', 'AO'),
    ]) {
      expect(
        AppLocale.resolve([locale], AppLocale.supported),
        const Locale('pt', 'BR'),
      );
    }
  });

  test(
    'resolution skips an otherwise supported variant absent from the build',
    () {
      expect(
        AppLocale.resolve(
          const [Locale('es', 'MX'), Locale('fr', 'CA')],
          const [Locale('en'), Locale('fr')],
        ),
        const Locale('fr'),
      );
    },
  );

  test(
    'missing, empty and unsupported device preferences fall back to English',
    () {
      for (final preferred in <List<Locale>?>[
        null,
        const [],
        const [Locale('zh')],
      ]) {
        expect(
          AppLocale.resolve(preferred, AppLocale.supported),
          const Locale('en'),
        );
      }
    },
  );

  test(
    'a nonempty available catalog without English falls back to its first item',
    () {
      // Production gen-l10n always supplies a nonempty supported catalog. An
      // empty available iterable is outside this resolver's declared use.
      expect(
        AppLocale.resolve(
          const [Locale('zh')],
          const [Locale('fr'), Locale('de')],
        ),
        const Locale('fr'),
      );
    },
  );

  test(
    'tagOf emits shipped canonical tags and a safe unsupported-language fallback',
    () {
      expect(AppLocale.tagOf(const Locale('es', 'ES')), 'es-419');
      expect(AppLocale.tagOf(const Locale('pt', 'PT')), 'pt-BR');
      expect(AppLocale.tagOf(const Locale('fr', 'CA')), 'fr');
      expect(AppLocale.tagOf(const Locale('zh', 'TW')), 'en');
    },
  );
}
