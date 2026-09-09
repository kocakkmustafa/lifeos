import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

void main() {
  final en = AppLocalizationsEn();
  final tr = AppLocalizationsTr();
  test('insight copy describes evidence, not a result or 90-day guarantee', () {
    expect(en.brainInsightsEmpty, contains('not guaranteed'));
    expect(tr.brainInsightsEmpty, contains('garanti edilmez'));
    expect(en.onboardingAhaExampleSubtitle, contains('not a prediction'));
    expect(tr.onboardingAhaExampleSubtitle, contains('bir öngörü değildir'));
    expect(en.brainInsightsRecordedData, 'RECORDED DATA');
    expect(tr.brainInsightsRecordedData, 'KAYDEDİLEN VERİLER');
  });
  test('offline AI copy discloses compatible device and prepared model', () {
    expect(en.yourDataProofBody, contains('supported devices'));
    expect(en.yourDataProofBody, contains('download and prepare'));
    expect(tr.yourDataProofBody, contains('desteklenen cihazlarda'));
    expect(tr.yourDataProofBody, contains('indirip hazırladıktan sonra'));
  });
  test('selecting onboarding water is not represented as a completed save', () {
    expect(en.onb2FirstLogCelebrate, contains('when you tap Continue'));
    expect(tr.onb2FirstLogCelebrate, contains("Devam'a dokunduğunda"));
    expect(en.onb2FirstLogCelebrate, isNot(contains('landed')));
  });
  test('new sale copy uses Premium and TR labels are localized', () {
    expect(en.onb2TryPro, 'Explore Premium');
    expect(tr.onb2TryPro, "Premium'u incele");
    expect(en.pw2HeroSub, isNot(contains(' Pro ')));
    expect(tr.financeMerchantLabel, 'İşletme');
    expect(tr.settingsRowIdentitySub, isNot(contains('sleep window')));
    expect(tr.healthReadinessLabel, isNot('READINESS'));
    expect(en.lifeJournalTemplatesSub, isNot(contains('Şükran')));
  });
}
