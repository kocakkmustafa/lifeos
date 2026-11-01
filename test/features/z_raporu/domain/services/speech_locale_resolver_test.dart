// UNRUN candidate. Pure resolver tests: the lists below are synthetic SDK
// responses, not observations of installed locales on any real device.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/z_raporu/domain/services/speech_locale_resolver.dart';

void main() {
  const selections = <String, String>{
    'tr': 'tr_TR',
    'en': 'en_US',
    'es-419': 'es_MX',
    'pt-BR': 'pt_BR',
    'de': 'de_DE',
    'fr': 'fr_FR',
    'ja': 'ja_JP',
    'ar': 'ar_SA',
  };
  for (final entry in selections.entries) {
    test('${entry.key} chooses a real identifier of the same language', () {
      expect(resolveSpeechLocale(entry.key, selections.values), entry.value);
    });
  }
  test(
    'exact tag wins even when another same-language variant comes first',
    () {
      expect(resolveSpeechLocale('pt-BR', ['pt_PT', 'pt_BR']), 'pt_BR');
    },
  );
  test(
    'case and underscore normalization do not alter the returned SDK ID',
    () {
      expect(resolveSpeechLocale('EN-us', ['en_GB', 'en_US']), 'en_US');
    },
  );
  test('numeric Latin-American region matches exactly when advertised', () {
    expect(resolveSpeechLocale('es-419', ['es_ES', 'es_419']), 'es_419');
  });
  test(
    'first same-language variant is deterministic without inventing a region',
    () {
      expect(resolveSpeechLocale('ar', ['ar_EG', 'ar_SA']), 'ar_EG');
    },
  );
  test('another language never becomes a default fallback', () {
    expect(resolveSpeechLocale('ja', ['en_US', 'tr_TR']), isNull);
  });
  test('empty SDK list is unavailable', () {
    expect(resolveSpeechLocale('de', const []), isNull);
  });
  for (final invalid in ['', 'en--US', 'en US', '_tr', '9']) {
    test('malformed requested tag "$invalid" does not select anything', () {
      expect(resolveSpeechLocale(invalid, ['tr_TR', 'en_US']), isNull);
    });
  }
  test(
    'malformed SDK identifiers and language-prefix collisions are ignored',
    () {
      expect(
        resolveSpeechLocale('en', ['', 'en--US', 'eng_US', 'tr_TR']),
        isNull,
      );
    },
  );
}
