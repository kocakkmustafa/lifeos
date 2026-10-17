import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

void main() {
  final en = AppLocalizationsEn();
  final tr = AppLocalizationsTr();
  test(
    'shared onboarding copy promises only platform-neutral manual tracking',
    () {
      expect(en.onb2SeedTrackingD, 'Quick add and manual entries');
      expect(tr.onb2SeedTrackingD, 'Hızlı ekleme ve manuel kayıtlar');
    },
  );
  test('settings footer never advertises a hardcoded app version', () {
    for (final footer in [en.settingsAppFooter, tr.settingsAppFooter]) {
      expect(footer, startsWith('LifeOS · '));
      expect(footer, isNot(matches(RegExp(r'\bv?\d+\.\d+\.\d+\b'))));
    }
  });
  test(
    'Turkish diagnostics labels describe application events, not health data',
    () {
      expect(
        tr.settingsRowDiagnosticsSub,
        'Uygulama durumu ve çökme raporları',
      );
      expect(tr.settingsRowHealthLogsTitle, 'Uygulama günlükleri');
      expect(
        tr.settingsRowHealthLogsSub,
        'Uygulamanın ayrıntılı olay kayıtları',
      );
    },
  );
  test('Turkish settings explanations do not fall back to English phrases', () {
    expect(tr.settingsRowSyncNowSub, 'Bulutla elle senkronizasyon');
    expect(
      tr.settingsRowPrivacySub,
      'Veri kontrolleri ve isteğe bağlı çökme raporları',
    );
    expect(
      tr.settingsRowProgramsSub,
      'Çok günlük programlar — 21 günlük sabah yenilenmesi, vb.',
    );
    expect(
      tr.settingsAppFooter,
      'LifeOS · Çevrimdışı öncelikli kişisel yaşam işletim sistemi.',
    );
  });
  test('insight copy describes evidence, not a result or 90-day guarantee', () {
    expect(en.brainInsightsEmpty, contains('not guaranteed'));
    expect(tr.brainInsightsEmpty, contains('garanti edilmez'));
    expect(en.onboardingAhaExampleSubtitle, contains('not a prediction'));
    expect(tr.onboardingAhaExampleSubtitle, contains('bir öngörü değildir'));
    expect(en.brainInsightsRecordedData, 'RECORDED DATA');
    expect(tr.brainInsightsRecordedData, 'KAYDEDİLEN VERİLER');
  });
  test(
    'offline logging remains available and online AI needs text approval',
    () {
      expect(en.yourDataProofBody, contains('Manual logging'));
      expect(en.yourDataProofBody, contains('approval of the exact text'));
      expect(en.yourDataProofBody, contains('when AI is unavailable'));
      expect(tr.yourDataProofBody, contains('Manuel kayıt'));
      expect(tr.yourDataProofBody, contains('tam metin onayın'));
      expect(tr.yourDataProofBody, contains('AI kullanılamadığında'));
    },
  );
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
