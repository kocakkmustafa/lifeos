import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

String _value(Map<String, dynamic> arb, String key) => arb[key] as String;

void main() {
  final en = _arb('en');
  final tr = _arb('tr');
  final generatedEn = File(
    'lib/l10n/app_localizations_en.dart',
  ).readAsStringSync();
  final generatedTr = File(
    'lib/l10n/app_localizations_tr.dart',
  ).readAsStringSync();
  final terms = File('docs/legal/terms.html').readAsStringSync();
  final subscriptionSource = File(
    'lib/core/services/subscription_service.dart',
  ).readAsStringSync();
  final reviewNotes = File(
    'docs/store/review-notes-template.md',
  ).readAsStringSync();
  final paywallSource = File(
    'lib/features/paywall/paywall_screen.dart',
  ).readAsStringSync();

  test('legal health source matches the shipped Android source label', () {
    for (final arb in [en, tr]) {
      for (final key in ['legalPrivacyS1P4', 'legalPrivacyS3P5']) {
        expect(_value(arb, key), contains(_value(arb, 'healthSourceAndroid')));
        expect(_value(arb, key), isNot(contains('Google Fit')));
      }
    }
  });

  test(
    'legal AI disclosure does not direct users to an absent off control',
    () {
      expect(_value(en, 'legalPrivacyS4P1'), isNot(contains('Me → Privacy')));
      expect(_value(tr, 'legalPrivacyS4P1'), isNot(contains('Ben → Gizlilik')));
      // Since 2b5479c3 the gateway disclosure states the boundary instead
      // of the older on-device hedge ('does not promise').
      expect(
        _value(en, 'legalPrivacyS4P1'),
        contains('not automatically attached'),
      );
      expect(_value(tr, 'legalPrivacyS4P1'), contains('otomatik eklenmez'));
      expect(
        _value(en, 'legalPrivacyS4P1'),
        contains('does not require AI or cloud sync'),
      );
      expect(
        _value(tr, 'legalPrivacyS4P1'),
        contains('AI veya bulut senkronizasyonu gerektirmez'),
      );
    },
  );

  test('deletion directions use the visible settings action labels', () {
    for (final arb in [en, tr]) {
      final path = [
        _value(arb, 'settingsTopBarTitle'),
        _value(arb, 'settingsGroupAccount'),
        _value(arb, 'settingsRowDeleteAccountTitle'),
      ].join(' → ');
      expect(_value(arb, 'legalPrivacyS5P4'), contains(path));
      expect(_value(arb, 'legalTermsS7P1'), contains(path));
    }
  });

  test(
    'deletion confirmation distinguishes a request from a verified result',
    () {
      for (final arb in [en, tr]) {
        final summary = _value(arb, 'settingsRowDeleteAccountSub');
        final confirmation = _value(arb, 'settingsDeleteDialogBulletData');
        final unconfirmed = _value(
          arb,
          'settingsRemoteDeletionUnconfirmedBody',
        );
        expect(summary, isNot(contains('All your data')));
        expect(summary, isNot(contains('Tüm verilerin')));
        expect(
          confirmation,
          contains(arb == en ? 'requests deletion' : 'silinmesi istenir'),
        );
        expect(
          confirmation,
          contains(arb == en ? 'cannot be confirmed' : 'doğrulanamazsa'),
        );
        expect(
          unconfirmed,
          contains(arb == en ? 'may still exist' : 'hâlâ mevcut olabilir'),
        );
      }
    },
  );

  test(
    'existing public technical identifier disclosure is rendered in app',
    () {
      expect(_value(en, 'legalPrivacyS1P9'), contains('app version'));
      expect(_value(tr, 'legalPrivacyS1P9'), contains('uygulama sürümü'));
      final screen = File(
        'lib/features/legal/legal_screen.dart',
      ).readAsStringSync();
      expect(screen, contains('l10n.legalPrivacyS1P9'));
    },
  );

  test('in-app legal dates match the locally generated legal site', () {
    // cabccff2 moved the terms to the 20 October 2026 revision; the local
    // site generator (docs/legal) carries the same dates. This binds the app
    // copy to that source; it is not a published-page or legal acceptance.
    // 2026-10-23: the privacy policy moved to the same 20 October 2026
    // revision as the terms (online AI and speech-recognition sections).
    // 2026-12-30: the privacy policy got a new age sentence and that day's
    // date; the terms did not change.
    expect(_value(en, 'legalPrivacyUpdatedDate'), '30 December 2026');
    expect(_value(tr, 'legalPrivacyUpdatedDate'), '30 Aralık 2026');
    expect(_value(en, 'legalTermsUpdatedDate'), '20 October 2026');
    expect(_value(tr, 'legalTermsUpdatedDate'), '20 Ekim 2026');
    final privacyPage = File('docs/legal/index.html').readAsStringSync();
    final termsPage = File('docs/legal/terms.html').readAsStringSync();
    for (final arb in [en, tr]) {
      expect(privacyPage, contains(_value(arb, 'legalPrivacyUpdatedDate')));
      expect(termsPage, contains(_value(arb, 'legalTermsUpdatedDate')));
    }
    expect(generatedEn, isNot(contains('14 May 2026')));
    expect(generatedTr, isNot(contains('14 Mayıs 2026')));
  });

  test('Sentry copy is opt-in and avoids personal-data absolutes', () {
    final enCopy = [
      _value(en, 'legalPrivacyS1P7'),
      _value(en, 'legalPrivacyS3P3'),
    ].join(' ');
    final trCopy = [
      _value(tr, 'legalPrivacyS1P7'),
      _value(tr, 'legalPrivacyS3P3'),
    ].join(' ');

    expect(enCopy.toLowerCase(), contains('explicitly enable'));
    expect(enCopy.toLowerCase(), contains('technical'));
    expect(enCopy.toLowerCase(), isNot(contains('contains no personal data')));
    expect(trCopy.toLowerCase(), contains('açıkça etkinleştir'));
    expect(trCopy.toLowerCase(), contains('teknik'));
    expect(trCopy.toLowerCase(), isNot(contains('kişisel veri içermez')));
  });

  test('AI privacy copy is conditional rather than an on-device absolute', () {
    final enCopy = [
      _value(en, 'legalPrivacyS1P8'),
      _value(en, 'legalPrivacyS3P2'),
      _value(en, 'legalPrivacyS4P1'),
    ].join(' ');
    final trCopy = [
      _value(tr, 'legalPrivacyS1P8'),
      _value(tr, 'legalPrivacyS3P2'),
      _value(tr, 'legalPrivacyS4P1'),
    ].join(' ');

    // Online AI (ae69541d/2b5479c3): optional, per-request exact approval,
    // nothing attached automatically.
    expect(enCopy.toLowerCase(), contains('separate approval'));
    expect(enCopy.toLowerCase(), contains('not automatically attached'));
    expect(enCopy.toLowerCase(), isNot(contains('all ai analysis')));
    expect(enCopy.toLowerCase(), isNot(contains('never leave the device')));
    expect(trCopy.toLowerCase(), contains('ayrı onay'));
    expect(trCopy.toLowerCase(), contains('otomatik eklenmez'));
    expect(trCopy.toLowerCase(), isNot(contains('tüm ai analizi')));
    expect(trCopy.toLowerCase(), isNot(contains('cihazdan çıkmaz')));
  });

  test('deletion copy requires remote confirmation and permits retention', () {
    final enCopy = _value(en, 'legalPrivacyS5P4');
    final trCopy = _value(tr, 'legalPrivacyS5P4');

    expect(enCopy.toLowerCase(), contains('separate confirmation'));
    expect(enCopy.toLowerCase(), contains('retained'));
    expect(enCopy.toLowerCase(), isNot(contains('all your data')));
    expect(trCopy.toLowerCase(), contains('ayrı tamamlanma onayı'));
    expect(trCopy.toLowerCase(), contains('saklanabilir'));
    expect(trCopy.toLowerCase(), isNot(contains('tüm verilerini sil')));
  });

  test(
    'IAP-TRUTH-10 runtime and review notes are Premium-only for new sales',
    () {
      final enCopy = _value(en, 'legalTermsS3P1');
      final trCopy = _value(tr, 'legalTermsS3P1');
      final combined = '$enCopy $trCopy $terms';

      expect(subscriptionSource, contains('lifeos.premium.monthly'));
      expect(subscriptionSource, contains('lifeos.premium.yearly'));
      expect(subscriptionSource, contains('kNewSaleProductIds'));
      expect(subscriptionSource, contains('kLegacyRestoreProductIds'));
      expect(
        subscriptionSource,
        isNot(contains('queryProductDetails(kProductIds)')),
      );
      expect(
        subscriptionSource,
        contains('purchase(SubscriptionProduct product)'),
      );
      expect(
        RegExp(
          r"_planHeader\(\s*context,\s*'Premium'",
          multiLine: true,
        ).hasMatch(paywallSource),
        isTrue,
      );
      expect(
        RegExp(
          r"_planHeader\(\s*context,\s*'(?:Plus|Pro)'",
          multiLine: true,
        ).hasMatch(paywallSource),
        isFalse,
      );
      expect(reviewNotes, contains('Premium'));
      expect(reviewNotes.toLowerCase(), contains('restore'));
      expect(reviewNotes, contains('Plus'));
      expect(reviewNotes, contains('Pro'));
      expect(enCopy.toLowerCase(), contains('signed app store or google play'));
      expect(
        enCopy.toLowerCase(),
        contains('not an offer of any specific plan'),
      );
      expect(enCopy.toLowerCase(), contains('restore or migration'));
      expect(
        trCopy.toLowerCase(),
        contains('imzalı app store veya google play'),
      );
      expect(
        trCopy.toLowerCase(),
        contains('belirli bir plan teklifi değildir'),
      );
      expect(trCopy.toLowerCase(), contains('geri yükleme veya geçiş'));
      // Public legal prose remains generic/fail-closed; the exact SKU truth is
      // bound by review notes plus runtime allowlists above.
      expect(
        combined,
        isNot(
          contains('Plus / Pro subscriptions are charged monthly or annually'),
        ),
      );
      expect(
        combined,
        isNot(contains('Plus / Pro abonelikler aylık veya yıllık ücretlidir')),
      );
    },
  );
}
