import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

void main() {
  final en = AppLocalizationsEn();
  final tr = AppLocalizationsTr();

  test('privacy hero describes optional sync, not universal no-network', () {
    expect(en.yourDataHero, 'Local logging. Optional cloud sync.');
    expect(tr.yourDataHero, 'Yerel kayıt. İsteğe bağlı bulut senkronu.');
    expect(en.yourDataWhereBody, contains('supported tracker records'));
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
    ];
    for (final value in values) {
      expect(
        value,
        isNot(
          matches(
            RegExp(
              r'SQLCipher|sqlite3mc|100%|never leave|asla çıkmaz|anonymous|anonim',
              caseSensitive: false,
            ),
          ),
        ),
      );
    }
    expect(en.yourDataAiBody, contains('compatible model'));
    expect(tr.yourDataAiBody.toLowerCase(), contains('uyumlu model'));
    expect(en.privacyHook3, contains('compatible model'));
    expect(tr.privacyHook3, contains('uyumlu model'));
    expect(en.onb2Proof3D, contains('supported device'));
    expect(tr.onb2Proof3D, contains('desteklenen cihaz'));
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
    expect(en.onb2ProFeatures, contains('supported devices'));
    expect(tr.onb2ProFeatures, contains('desteklenen cihazlarda'));
  });
}
