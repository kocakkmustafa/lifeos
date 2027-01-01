// Prepared only: copy to test/l10n/locale14_contract_test.dart after integration.
// No SDK/native/human acceptance has been run for these tests.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/features/z_raporu/domain/services/speech_locale_resolver.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  const hans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
  test('fourteen product choices exclude three generation aliases', () {
    final product = AppLocale.supported.map((l) => l.toLanguageTag()).toSet();
    expect(product, {
      'tr',
      'en',
      'es-419',
      'pt-BR',
      'de',
      'fr',
      'ja',
      'ar',
      'it',
      'ko',
      'id',
      'pl',
      'hi',
      'zh-Hans',
    });
    expect(AppLocale.names.keys.toSet(), product);
    expect(
      AppLocalizations.supportedLocales.map((l) => l.toLanguageTag()).toSet(),
      {...product, 'es', 'pt', 'zh'},
    );
  });

  test('stored Simplified tag retains script without fabricating region', () {
    expect(AppLocale.fromStoredTag('zh_Hans'), hans);
    expect(AppLocale.fromStoredTag('ZH-hAnS'), hans);
    for (final tag in ['zh', 'zh-CN', 'zh-Hant', 'zh-TW']) {
      expect(AppLocale.fromStoredTag(tag), isNull, reason: tag);
    }
  });

  test(
    'device Simplified preferences resolve but Traditional falls through',
    () {
      for (final locale in [
        hans,
        const Locale('zh'),
        const Locale('zh', 'CN'),
        const Locale('zh', 'SG'),
      ]) {
        expect(AppLocale.resolve([locale], AppLocale.supported), hans);
      }
      for (final locale in [
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        const Locale('zh', 'TW'),
        const Locale('zh', 'HK'),
        const Locale('zh', 'MO'),
      ]) {
        expect(
          AppLocale.resolve([locale, const Locale('pl')], AppLocale.supported),
          const Locale('pl'),
        );
        expect(
          AppLocale.resolve([locale], AppLocale.supported),
          const Locale('en'),
        );
      }
    },
  );

  test(
    'Simplified speech selects only exact advertised same-script identifiers',
    () {
      expect(resolveSpeechLocale('zh-Hans', ['zh_TW', 'zh_CN']), 'zh_CN');
      expect(resolveSpeechLocale('zh-Hans', ['zh_HK', 'zh_SG']), 'zh_SG');
      expect(
        resolveSpeechLocale('zh-Hans', ['zh_Hant', 'zh_Hans_CN']),
        'zh_Hans_CN',
      );
      expect(
        resolveSpeechLocale('zh-Hans', ['zh_TW', 'zh_HK', 'zh_Hant', 'zh']),
        isNull,
      );
      expect(resolveSpeechLocale('zh-Hans', []), isNull);
      // A returned list member does not prove recognition/offline capability.
    },
  );
}
