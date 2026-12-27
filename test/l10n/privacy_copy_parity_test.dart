import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

void main() {
  final en = AppLocalizationsEn();
  final tr = AppLocalizationsTr();

  test('privacy hero describes optional sync, not universal no-network', () {
    expect(en.yourDataHero, 'Local logging. Manual entries work offline.');
    expect(tr.yourDataHero, 'Yerel kayıt. Elle girişler çevrimdışı çalışır.');
    expect(en.yourDataWhereBody, contains('supported measurement records'));
    expect(tr.yourDataWhereBody, contains('desteklenen takip kayıtları'));
    expect(en.yourDataSyncBody, contains('not a complete backup'));
    expect(tr.yourDataSyncBody, contains('eksiksiz yedeği değildir'));
    expect(en.onb2HeroQuote, en.yourDataHero);
    expect(tr.onb2HeroQuote, tr.yourDataHero);
    expect(en.privacyHook5, contains('Optional connections'));
    expect(tr.privacyHook5, contains('İsteğe bağlı bağlantılar'));
  });

  test('general privacy copy does not overstate cipher or anonymity', () {
    final values = [
      en.yourDataWhereBody,
      tr.yourDataWhereBody,
      en.yourDataAiBody,
      tr.yourDataAiBody,
      en.yourDataSyncBody,
      tr.yourDataSyncBody,
      en.brainSettingsPrivacyCard,
      tr.brainSettingsPrivacyCard,
      en.privacyHook2,
      tr.privacyHook2,
      en.onb2Proof1D,
      tr.onb2Proof1D,
      en.privacyYourDataBody3,
      tr.privacyYourDataBody3,
      en.privacySyncBody2,
      tr.privacySyncBody2,
      en.privacyCrashReportsBody,
      tr.privacyCrashReportsBody,
      en.privacyCrashReportsToggle,
      tr.privacyCrashReportsToggle,
      en.legalPrivacyS2P1,
      tr.legalPrivacyS2P1,
      en.legalPrivacyS2P2,
      tr.legalPrivacyS2P2,
      en.legalPrivacyS3P1,
      tr.legalPrivacyS3P1,
    ];
    for (final value in values) {
      expect(
        value,
        isNot(
          matches(
            RegExp(
              r'SQLCipher|sqlite3mc|100%|never leave|asla çıkmaz|anonymous|anonim|No data.*shared|Hiçbir veri.*paylaşılmaz|EU region|AB bölgesi|avoid data loss|veri kaybını önlemek',
              caseSensitive: false,
            ),
          ),
        ),
      );
    }
    expect(en.yourDataAiBody, contains('separate approval for each request'));
    expect(tr.yourDataAiBody, contains('onay'));
    expect(en.privacyHook3, contains('approval of the exact text'));
    expect(tr.privacyHook3, contains('tam metin onayın'));
    expect(en.onb2Proof3D, contains('When online AI is available'));
    expect(tr.onb2Proof3D, contains('Çevrimiçi AI kullanılabildiğinde'));
  });

  test('health permission copy preserves platform source and user control', () {
    expect(en.healthConnectBody('Apple Health'), contains('Apple Health'));
    expect(en.healthConnectBody('Apple Health'), contains('you allow'));
    expect(tr.healthConnectBody('Health Connect'), contains('Health Connect'));
    expect(tr.healthConnectBody('Health Connect'), contains('izin verdiğin'));
    expect(en.healthConnectBody('Apple Health'), isNot(contains('encrypted')));
    expect(tr.healthConnectBody('Health Connect'), isNot(contains('şifreli')));
  });

  test('Premium does not promise inactive encrypted sync or universal AI', () {
    expect(en.onb2ProFeatures, isNot(contains('encrypted sync')));
    expect(tr.onb2ProFeatures, isNot(contains('şifreli sync')));
    expect(
      en.onb2ProFeatures,
      contains('when available, with per-request text approval'),
    );
    expect(tr.onb2ProFeatures, contains('her istekte metin onaylı çevrimiçi AI'));
  });
}
