import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'support/finance_locale_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final fixture in financeLocaleFixtures) {
    test(
      '${fixture.tag} fixture loads its real canonical catalog and substitutes placeholders',
      () async {
        final locale = fixture.requireShippedLocale();
        final l10n = await AppLocalizations.delegate.load(locale);
        fixture.expectCatalog(l10n);
        // Literal sentinels prove substitution without asserting English prose,
        // formatted currency, or a different locale's word/order conventions.
        final total = l10n.financeBudgetOfTotal('TOTAL_SENTINEL');
        expect(total, contains('TOTAL_SENTINEL'));
        expect(total, isNot(contains('{total}')));
        final eta = l10n.financeGoalsEtaMonths(7, 'AMOUNT_SENTINEL');
        expect(eta, contains('AMOUNT_SENTINEL'));
        expect(eta, contains('7'));
        expect(eta, isNot(contains('{months}')));
        expect(eta, isNot(contains('{amount}')));
      },
    );
  }

  test(
    'stored region tags accept underscore/case normalization without losing the approved region',
    () {
      for (final (stored, expected) in [
        ('es_419', 'es-419'),
        ('ES-419', 'es-419'),
        ('pt_BR', 'pt-BR'),
        ('PT-br', 'pt-BR'),
        ('zh_Hans', 'zh-Hans'),
        ('ZH-hAnS', 'zh-Hans'),
      ]) {
        expect(AppLocale.fromStoredTag(stored)?.toLanguageTag(), expected);
      }
      expect(AppLocale.fromStoredTag('ru'), isNull);
      expect(AppLocale.fromStoredTag('zh'), isNull);
    },
  );

  test(
    'device preference resolution uses approved Spanish/Portuguese regions and ordered fallback',
    () {
      for (final fixture in financeLocaleFixtures) {
        fixture.requireShippedLocale();
      }
      final available = AppLocalizations.supportedLocales;
      expect(
        AppLocale.resolve(const [
          Locale('es', 'MX'),
        ], available).toLanguageTag(),
        'es-419',
      );
      expect(
        AppLocale.resolve(const [
          Locale('pt', 'PT'),
        ], available).toLanguageTag(),
        'pt-BR',
      );
      expect(
        AppLocale.resolve(const [
          Locale('ru'),
          Locale('fr'),
        ], available).toLanguageTag(),
        'fr',
      );
      expect(
        AppLocale.resolve(const [Locale('ru')], available).toLanguageTag(),
        'en',
      );
    },
  );
}
