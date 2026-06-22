import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
  ];

  /// No description provided for @health.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get health;

  /// No description provided for @finance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get finance;

  /// No description provided for @education.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get education;

  /// No description provided for @life.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam'**
  String get life;

  /// No description provided for @profile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @steps.
  ///
  /// In tr, this message translates to:
  /// **'Adımlar'**
  String get steps;

  /// No description provided for @sleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get sleep;

  /// No description provided for @heartRate.
  ///
  /// In tr, this message translates to:
  /// **'Nabız'**
  String get heartRate;

  /// No description provided for @weight.
  ///
  /// In tr, this message translates to:
  /// **'Kilo'**
  String get weight;

  /// No description provided for @budget.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe'**
  String get budget;

  /// No description provided for @goals.
  ///
  /// In tr, this message translates to:
  /// **'Hedefler'**
  String get goals;

  /// No description provided for @journal.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get journal;

  /// No description provided for @vehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get vehicle;

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @search.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In tr, this message translates to:
  /// **'Hata'**
  String get error;

  /// No description provided for @success.
  ///
  /// In tr, this message translates to:
  /// **'Başarılı'**
  String get success;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get retry;

  /// No description provided for @version.
  ///
  /// In tr, this message translates to:
  /// **'Versiyon'**
  String get version;

  /// No description provided for @calories.
  ///
  /// In tr, this message translates to:
  /// **'Kalori'**
  String get calories;

  /// No description provided for @protein.
  ///
  /// In tr, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @carbs.
  ///
  /// In tr, this message translates to:
  /// **'Karbonhidrat'**
  String get carbs;

  /// No description provided for @fat.
  ///
  /// In tr, this message translates to:
  /// **'Yağ'**
  String get fat;

  /// No description provided for @fiber.
  ///
  /// In tr, this message translates to:
  /// **'Lif'**
  String get fiber;

  /// No description provided for @water.
  ///
  /// In tr, this message translates to:
  /// **'Su'**
  String get water;

  /// No description provided for @medicalDisclaimerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tıbbi Sorumluluk Reddi'**
  String get medicalDisclaimerTitle;

  /// No description provided for @medicalDisclaimerBody.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS, kişisel sağlık metriklerini takip etmen için tasarlanmış bir araçtır. Uygulama; tanı koymak, hastalık tedavi etmek veya tıbbi öneri sunmak için tasarlanmamıştır. Uygulamadaki veriler ve içgörüler, bir hekimin yerine geçmez.\n\nSağlığınla ilgili bir kararı yalnızca LifeOS verisine dayanarak alma. Herhangi bir semptom, ilaç veya tedavi konusunda mutlaka yetkili bir sağlık uzmanıyla görüş.\n\nAcil bir durumda 112\'yi ara.\n\nLifeOS kullanımı, bu sorumluluk reddini kabul ettiğin anlamına gelir.'**
  String get medicalDisclaimerBody;

  /// No description provided for @medicalDisclaimerAcceptCheckbox.
  ///
  /// In tr, this message translates to:
  /// **'Okudum ve kabul ediyorum'**
  String get medicalDisclaimerAcceptCheckbox;

  /// No description provided for @medicalDisclaimerAcceptButton.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get medicalDisclaimerAcceptButton;

  /// No description provided for @medicalDisclaimerCloseButton.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get medicalDisclaimerCloseButton;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @restorePurchases.
  ///
  /// In tr, this message translates to:
  /// **'Geri Yükle'**
  String get restorePurchases;

  /// No description provided for @restoreCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme tamamlandı.'**
  String get restoreCompleted;

  /// No description provided for @subscriptionActivated.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliğin başarıyla aktifleşti.'**
  String get subscriptionActivated;

  /// No description provided for @addVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç Ekle'**
  String get addVehicle;

  /// No description provided for @invalidNumber.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen geçerli bir sayı gir'**
  String get invalidNumber;

  /// No description provided for @biologicalAge.
  ///
  /// In tr, this message translates to:
  /// **'Biyolojik Yaş'**
  String get biologicalAge;

  /// No description provided for @brainTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Beyin'**
  String get brainTopBarLabel;

  /// No description provided for @brainCrossPatternsHero.
  ///
  /// In tr, this message translates to:
  /// **'Çapraz örüntüler.'**
  String get brainCrossPatternsHero;

  /// No description provided for @brainInsightsLoadError.
  ///
  /// In tr, this message translates to:
  /// **'İçgörüler yüklenemedi: {error}'**
  String brainInsightsLoadError(Object error);

  /// No description provided for @brainAskSectionLabel.
  ///
  /// In tr, this message translates to:
  /// **'BEYNE SOR'**
  String get brainAskSectionLabel;

  /// No description provided for @brainAskHelper.
  ///
  /// In tr, this message translates to:
  /// **'Kendi yaşam verine dayalı bir soru sor — örn. \"en iyi uyuduğum günlerde ne yapıyorum?\"'**
  String get brainAskHelper;

  /// No description provided for @brainAskThinking.
  ///
  /// In tr, this message translates to:
  /// **'Beyin düşünüyor…'**
  String get brainAskThinking;

  /// No description provided for @brainAskButton.
  ///
  /// In tr, this message translates to:
  /// **'Beyne sor'**
  String get brainAskButton;

  /// No description provided for @brainDisclaimerShort.
  ///
  /// In tr, this message translates to:
  /// **'Öneriler bilgilendirme amaçlıdır; teşhis/yatırım tavsiyesi değildir.'**
  String get brainDisclaimerShort;

  /// No description provided for @brainInsightsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz örüntü yok — beynin en az 5 günlük kesişen veriye ihtiyacı var.\nAynı iki şeyi (örn. mood + uyku) 5 gün boyunca logla; ilk alanlar-arası bağlantın burada belirecek.'**
  String get brainInsightsEmpty;

  /// No description provided for @brainInsightsEmptyCta.
  ///
  /// In tr, this message translates to:
  /// **'Şablonla başla'**
  String get brainInsightsEmptyCta;

  /// No description provided for @brainInsightActionCta.
  ///
  /// In tr, this message translates to:
  /// **'Bunu rutine çevir'**
  String get brainInsightActionCta;

  /// No description provided for @brainInsightsSummary.
  ///
  /// In tr, this message translates to:
  /// **'{total} ilişki yakaladım — {strong} güçlü işaret. Hangisine bakmak istersin?'**
  String brainInsightsSummary(Object total, Object strong);

  /// No description provided for @brainFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü · {count}'**
  String brainFilterAll(Object count);

  /// No description provided for @brainFilterStrong.
  ///
  /// In tr, this message translates to:
  /// **'Güçlü · {count}'**
  String brainFilterStrong(Object count);

  /// No description provided for @brainInsightsLast90Days.
  ///
  /// In tr, this message translates to:
  /// **'SON 90 GÜN'**
  String get brainInsightsLast90Days;

  /// No description provided for @brainNoStrongInFilter.
  ///
  /// In tr, this message translates to:
  /// **'Bu filtrede güçlü örüntü yok.'**
  String get brainNoStrongInFilter;

  /// No description provided for @brainCorrelationFootnote.
  ///
  /// In tr, this message translates to:
  /// **'Örüntüler korelasyondur. Güç ≥ 0.7 sağlam · 0.5–0.7 olası. Nedensellik ima etmez — birlikte değişen sinyallerdir.'**
  String get brainCorrelationFootnote;

  /// No description provided for @brainInsightSentencePositive.
  ///
  /// In tr, this message translates to:
  /// **'\"{a}\" yükseldikçe \"{b}\" da yükselme eğiliminde.'**
  String brainInsightSentencePositive(Object a, Object b);

  /// No description provided for @brainInsightSentenceNegative.
  ///
  /// In tr, this message translates to:
  /// **'\"{a}\" yükseldikçe \"{b}\" düşme eğiliminde.'**
  String brainInsightSentenceNegative(Object a, Object b);

  /// No description provided for @brainInsightStrengthLabel.
  ///
  /// In tr, this message translates to:
  /// **'güç'**
  String get brainInsightStrengthLabel;

  /// No description provided for @brainInsightDetailMeasured.
  ///
  /// In tr, this message translates to:
  /// **'{note}\n{n} ortak günde ölçüldü (r = {r}).'**
  String brainInsightDetailMeasured(Object note, Object n, Object r);

  /// No description provided for @brainInsightHideWrong.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış · gizle'**
  String get brainInsightHideWrong;

  /// No description provided for @brainMiniChartInsufficient.
  ///
  /// In tr, this message translates to:
  /// **'yetersiz veri'**
  String get brainMiniChartInsufficient;

  /// No description provided for @brainAskFieldHint.
  ///
  /// In tr, this message translates to:
  /// **'Beynine bir soru sor…'**
  String get brainAskFieldHint;

  /// No description provided for @brainAnswerNeedsModel.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet için cihaz-içi AI modeli gerekir (Ayarlar → \"Beyin AI\'sını indir\"). O zamana dek yukarıdaki örüntüler, rutinlerini işaretledikçe verinden çıkan bağları gösterir.'**
  String get brainAnswerNeedsModel;

  /// No description provided for @brainAnswerRoleTag.
  ///
  /// In tr, this message translates to:
  /// **'BEYİN'**
  String get brainAnswerRoleTag;

  /// No description provided for @brainAnswerGroundedCells.
  ///
  /// In tr, this message translates to:
  /// **'Dayandığı {count} hücre — yalnızca senin verin.'**
  String brainAnswerGroundedCells(Object count);

  /// No description provided for @brainSettingsTopBar.
  ///
  /// In tr, this message translates to:
  /// **'Beyin Ayarları'**
  String get brainSettingsTopBar;

  /// No description provided for @brainSettingsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz-içi beyninin durumu, gizliliği ve yönetimi — hepsi senin kontrolünde.'**
  String get brainSettingsSubtitle;

  /// No description provided for @brainSettingsPrivacySection.
  ///
  /// In tr, this message translates to:
  /// **'🔒 GİZLİLİK'**
  String get brainSettingsPrivacySection;

  /// No description provided for @brainSettingsAiModelSection.
  ///
  /// In tr, this message translates to:
  /// **'🧩 AI MODEL DURUMU'**
  String get brainSettingsAiModelSection;

  /// No description provided for @brainSettingsModelReadError.
  ///
  /// In tr, this message translates to:
  /// **'Model durumu okunamadı: {error}'**
  String brainSettingsModelReadError(Object error);

  /// No description provided for @brainSettingsPreparing.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlanıyor…'**
  String get brainSettingsPreparing;

  /// No description provided for @brainSettingsDownloadAi.
  ///
  /// In tr, this message translates to:
  /// **'Beyin AI\'sını indir'**
  String get brainSettingsDownloadAi;

  /// No description provided for @brainModelDownloadConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'AI modeli indirilsin mi?'**
  String get brainModelDownloadConfirmTitle;

  /// No description provided for @brainModelDownloadConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz-içi AI modeli büyük bir indirmedir (~2,4 GB). Wi-Fi önerilir — hücresel veride ek ücret oluşabilir. Tamamen opsiyoneldir: LifeOS\'un diğer tüm özellikleri modelsiz çalışır ve verin cihazdan çıkmaz.'**
  String get brainModelDownloadConfirmBody;

  /// No description provided for @brainModelDownloadConfirmCta.
  ///
  /// In tr, this message translates to:
  /// **'İndir'**
  String get brainModelDownloadConfirmCta;

  /// No description provided for @brainSettingsCycleSection.
  ///
  /// In tr, this message translates to:
  /// **'🩸 REGL / DÖNGÜ TAKİBİ'**
  String get brainSettingsCycleSection;

  /// No description provided for @brainSettingsCycleDesc.
  ///
  /// In tr, this message translates to:
  /// **'Tamamen cihazında kalır. Açarsan Bugün ekranında bir döngü kartı belirir; faz bilgisi mood/uyku ile birlikte içgörüye katılır.'**
  String get brainSettingsCycleDesc;

  /// No description provided for @brainSettingsOpenCycleTracking.
  ///
  /// In tr, this message translates to:
  /// **'Döngü takibini aç'**
  String get brainSettingsOpenCycleTracking;

  /// No description provided for @brainSettingsCycleCardOpened.
  ///
  /// In tr, this message translates to:
  /// **'Bugün ekranında döngü kartı açıldı.'**
  String get brainSettingsCycleCardOpened;

  /// No description provided for @brainSettingsStatsSection.
  ///
  /// In tr, this message translates to:
  /// **'📊 BEYİN İSTATİSTİĞİ'**
  String get brainSettingsStatsSection;

  /// No description provided for @brainSettingsCellCountReadError.
  ///
  /// In tr, this message translates to:
  /// **'Hücre sayısı okunamadı: {error}'**
  String brainSettingsCellCountReadError(Object error);

  /// No description provided for @brainSettingsResetSection.
  ///
  /// In tr, this message translates to:
  /// **'🗑 BEYNİ SIFIRLA'**
  String get brainSettingsResetSection;

  /// No description provided for @brainSettingsResetDesc.
  ///
  /// In tr, this message translates to:
  /// **'Beynindeki tüm bilgi hücrelerini kalıcı olarak siler. Geri alınamaz — dikkatli ol.'**
  String get brainSettingsResetDesc;

  /// No description provided for @brainSettingsResetting.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlanıyor…'**
  String get brainSettingsResetting;

  /// No description provided for @brainSettingsResetButton.
  ///
  /// In tr, this message translates to:
  /// **'Beyni sıfırla'**
  String get brainSettingsResetButton;

  /// No description provided for @brainSettingsDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Beynin cihazında, şifreli kalır. Öneriler bilgilendirme amaçlıdır; teşhis/yatırım tavsiyesi değildir.'**
  String get brainSettingsDisclaimer;

  /// No description provided for @brainSettingsPrivacyCard.
  ///
  /// In tr, this message translates to:
  /// **'Beynin %100 cihazında, şifreli (sqlite3mc). Hiçbir kişisel veri dışarı çıkmaz. Yalnız fiyat/haber/hava için anonim sorgu gider.'**
  String get brainSettingsPrivacyCard;

  /// No description provided for @brainSettingsModelNotDownloaded.
  ///
  /// In tr, this message translates to:
  /// **'AI beyni henüz indirilmedi. İndirdiğinde günlerini otomatik yapılandırır ve beyne kişisel sorular sorabilirsin. O zamana dek beyin yalnızca senin elle verdiğin bilgiden örüntü çıkarır.'**
  String get brainSettingsModelNotDownloaded;

  /// No description provided for @brainSettingsModelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Model'**
  String get brainSettingsModelLabel;

  /// No description provided for @brainSettingsTierLabel.
  ///
  /// In tr, this message translates to:
  /// **'Katman'**
  String get brainSettingsTierLabel;

  /// No description provided for @brainSettingsStatusLabel.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get brainSettingsStatusLabel;

  /// No description provided for @brainSettingsStatusLoaded.
  ///
  /// In tr, this message translates to:
  /// **'Yüklü'**
  String get brainSettingsStatusLoaded;

  /// No description provided for @brainSettingsStatusDownloaded.
  ///
  /// In tr, this message translates to:
  /// **'İndirildi'**
  String get brainSettingsStatusDownloaded;

  /// No description provided for @brainSettingsStatusNotDownloaded.
  ///
  /// In tr, this message translates to:
  /// **'İndirilmedi'**
  String get brainSettingsStatusNotDownloaded;

  /// No description provided for @brainSettingsCapabilitiesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yetenekler'**
  String get brainSettingsCapabilitiesLabel;

  /// No description provided for @brainTierBasic.
  ///
  /// In tr, this message translates to:
  /// **'Temel (yalnız metin)'**
  String get brainTierBasic;

  /// No description provided for @brainTierStandard.
  ///
  /// In tr, this message translates to:
  /// **'Standart (metin + RAG)'**
  String get brainTierStandard;

  /// No description provided for @brainTierFull.
  ///
  /// In tr, this message translates to:
  /// **'Tam (çok-modlu)'**
  String get brainTierFull;

  /// No description provided for @brainTierNone.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get brainTierNone;

  /// No description provided for @brainCapabilityGenerate.
  ///
  /// In tr, this message translates to:
  /// **'Metin üretimi'**
  String get brainCapabilityGenerate;

  /// No description provided for @brainCapabilityEmbed.
  ///
  /// In tr, this message translates to:
  /// **'Anlamsal arama'**
  String get brainCapabilityEmbed;

  /// No description provided for @brainCapabilityFunctionCall.
  ///
  /// In tr, this message translates to:
  /// **'Yapılandırılmış çıkarım'**
  String get brainCapabilityFunctionCall;

  /// No description provided for @brainCapabilityTranscribe.
  ///
  /// In tr, this message translates to:
  /// **'Sesi metne çevirme'**
  String get brainCapabilityTranscribe;

  /// No description provided for @brainCapabilityVision.
  ///
  /// In tr, this message translates to:
  /// **'Görsel anlama'**
  String get brainCapabilityVision;

  /// No description provided for @brainSettingsCellCountEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Beyninde henüz bilgi hücresi yok. \"Beyin Kurulumu\" ile tohumla ya da \"Z-Rapor\" ile gününü işle.'**
  String get brainSettingsCellCountEmpty;

  /// No description provided for @brainSettingsCellCount.
  ///
  /// In tr, this message translates to:
  /// **'Beyninde {count} bilgi hücresi var.'**
  String brainSettingsCellCount(Object count);

  /// No description provided for @brainSettingsDownloadSnack.
  ///
  /// In tr, this message translates to:
  /// **'AI modeli indiriliyor/yükleniyor… İlk model büyük (~2.4GB) — Wi-Fi önerilir. Tamamlanınca durum güncellenir.'**
  String get brainSettingsDownloadSnack;

  /// No description provided for @brainSettingsDownloadSuccess.
  ///
  /// In tr, this message translates to:
  /// **'AI beyni hazır ✅ — öneriler artık cihazda üretilecek.'**
  String get brainSettingsDownloadSuccess;

  /// No description provided for @brainSettingsDownloadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Model yüklenemedi. Gereken: ağ + yeterli cihaz belleği (embedder/1B için HuggingFace token). Tekrar deneyebilirsin.'**
  String get brainSettingsDownloadFailed;

  /// No description provided for @brainSettingsResetDone.
  ///
  /// In tr, this message translates to:
  /// **'Beynin sıfırlandı.'**
  String get brainSettingsResetDone;

  /// No description provided for @brainSettingsResetDialogBody.
  ///
  /// In tr, this message translates to:
  /// **'Beynindeki TÜM bilgi hücreleri (sağlık profili, hedefler, işlenen günler, çıkarılan örüntüler) kalıcı olarak silinir.'**
  String get brainSettingsResetDialogBody;

  /// No description provided for @brainSettingsResetIrreversible.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz.'**
  String get brainSettingsResetIrreversible;

  /// No description provided for @brainSettingsCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get brainSettingsCancel;

  /// No description provided for @brainSetupTopBar.
  ///
  /// In tr, this message translates to:
  /// **'Beyin Kurulumu'**
  String get brainSetupTopBar;

  /// No description provided for @brainSetupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beynini tohumla'**
  String get brainSetupTitle;

  /// No description provided for @brainSetupSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Verdiğin bilgiler CİHAZINDA kalır; sana özel beynini oluşturur. Hiçbiri buluta gönderilmez — istediğin kadarını paylaş, hepsi opsiyonel.'**
  String get brainSetupSubtitle;

  /// No description provided for @brainSetupHealthSection.
  ///
  /// In tr, this message translates to:
  /// **'🩺 SAĞLIK PROFİLİ'**
  String get brainSetupHealthSection;

  /// No description provided for @brainSetupHealthDesc.
  ///
  /// In tr, this message translates to:
  /// **'Beynin önerilerini güvenli tutması için — eklediklerin teşhis değil, yalnızca bağlamdır.'**
  String get brainSetupHealthDesc;

  /// No description provided for @brainSetupDiseasesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hastalıklar'**
  String get brainSetupDiseasesLabel;

  /// No description provided for @brainSetupDiseasesHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Tip 2 diyabet'**
  String get brainSetupDiseasesHint;

  /// No description provided for @brainSetupAllergiesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Alerjiler'**
  String get brainSetupAllergiesLabel;

  /// No description provided for @brainSetupAllergiesHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Fıstık, polen'**
  String get brainSetupAllergiesHint;

  /// No description provided for @brainSetupMedicationsLabel.
  ///
  /// In tr, this message translates to:
  /// **'İlaçlar'**
  String get brainSetupMedicationsLabel;

  /// No description provided for @brainSetupMedicationsHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Metformin'**
  String get brainSetupMedicationsHint;

  /// No description provided for @brainSetupSupplementsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Takviyeler'**
  String get brainSetupSupplementsLabel;

  /// No description provided for @brainSetupSupplementsHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. D vitamini, omega-3'**
  String get brainSetupSupplementsHint;

  /// No description provided for @brainSetupCurrentSelfSection.
  ///
  /// In tr, this message translates to:
  /// **'🪞 ŞU ANKİ BEN'**
  String get brainSetupCurrentSelfSection;

  /// No description provided for @brainSetupCurrentSelfHint.
  ///
  /// In tr, this message translates to:
  /// **'Şu an kendini nasıl tanımlarsın?'**
  String get brainSetupCurrentSelfHint;

  /// No description provided for @brainSetupDreamSelfSection.
  ///
  /// In tr, this message translates to:
  /// **'✨ HAYALİMDEKİ BEN'**
  String get brainSetupDreamSelfSection;

  /// No description provided for @brainSetupDreamSelfHint.
  ///
  /// In tr, this message translates to:
  /// **'Olmak istediğin?'**
  String get brainSetupDreamSelfHint;

  /// No description provided for @brainSetupGoalsSection.
  ///
  /// In tr, this message translates to:
  /// **'🎯 HEDEFLER'**
  String get brainSetupGoalsSection;

  /// No description provided for @brainSetupGoalsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Somut ya da soyut olabilir.'**
  String get brainSetupGoalsDesc;

  /// No description provided for @brainSetupGoalsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hedeflerin'**
  String get brainSetupGoalsLabel;

  /// No description provided for @brainSetupGoalsHint.
  ///
  /// In tr, this message translates to:
  /// **'Maraton koşmak / Daha az ekran…'**
  String get brainSetupGoalsHint;

  /// No description provided for @brainSetupSeeding.
  ///
  /// In tr, this message translates to:
  /// **'Beyin kuruluyor…'**
  String get brainSetupSeeding;

  /// No description provided for @brainSetupBuildButton.
  ///
  /// In tr, this message translates to:
  /// **'Beynimi oluştur'**
  String get brainSetupBuildButton;

  /// No description provided for @brainSetupSkipButton.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik geç'**
  String get brainSetupSkipButton;

  /// No description provided for @brainSetupNeedAtLeastOne.
  ///
  /// In tr, this message translates to:
  /// **'Beynini oluşturmak için en az bir bilgi ekle (hastalık, hedef ya da \"şu anki ben\").'**
  String get brainSetupNeedAtLeastOne;

  /// No description provided for @brainSetupBuiltSnack.
  ///
  /// In tr, this message translates to:
  /// **'Beynin {count} bilgiyle kuruldu.'**
  String brainSetupBuiltSnack(Object count);

  /// No description provided for @brainSetupResultSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Beynin {count} bilgiyle kuruldu. Artık günlerini yalnızca senin verinden okumaya hazır.'**
  String brainSetupResultSuccess(Object count);

  /// No description provided for @brainSetupResultEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Beyne eklenecek bilgi bulunamadı. Dilersen alanları doldurup tekrar dene.'**
  String get brainSetupResultEmpty;

  /// No description provided for @brainSetupResultRoleTag.
  ///
  /// In tr, this message translates to:
  /// **'BEYİN · KURULDU'**
  String get brainSetupResultRoleTag;

  /// No description provided for @brainSetupDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Verdiğin bilgiler cihazında kalır. Öneriler bilgilendirme amaçlıdır; teşhis/yatırım tavsiyesi değildir.'**
  String get brainSetupDisclaimer;

  /// No description provided for @brainSetupAddButton.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get brainSetupAddButton;

  /// No description provided for @brainZReportTopBar.
  ///
  /// In tr, this message translates to:
  /// **'Z-Rapor'**
  String get brainZReportTopBar;

  /// No description provided for @brainZReportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günü beyne işle'**
  String get brainZReportTitle;

  /// No description provided for @brainZReportSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Akşam birkaç cümleyle gününü anlat — beyin, yalnızca SENİN verinden, cihazında gizli kalarak öğrenir.'**
  String get brainZReportSubtitle;

  /// No description provided for @brainZReportVoiceSection.
  ///
  /// In tr, this message translates to:
  /// **'🎙 SESLİ RAPOR'**
  String get brainZReportVoiceSection;

  /// No description provided for @brainZReportVoiceDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı başlat, gününü anlat, durdur. Çözümlenince aşağıdaki metni düzenleyebilir — ya da elle de yazabilirsin.'**
  String get brainZReportVoiceDesc;

  /// No description provided for @brainZReportFoodSection.
  ///
  /// In tr, this message translates to:
  /// **'🍽 YEMEK FOTOĞRAFI'**
  String get brainZReportFoodSection;

  /// No description provided for @brainZReportFoodDesc.
  ///
  /// In tr, this message translates to:
  /// **'Öğünlerini fotoğrafla — AI hazır olunca her kareyi otomatik analiz eder (yemek sınıfı + porsiyon).'**
  String get brainZReportFoodDesc;

  /// No description provided for @brainZReportTakePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf çek'**
  String get brainZReportTakePhoto;

  /// No description provided for @brainZReportPickGallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden seç'**
  String get brainZReportPickGallery;

  /// No description provided for @brainZReportAutoAnalyzed.
  ///
  /// In tr, this message translates to:
  /// **'AI hazır olunca otomatik analiz edilir.'**
  String get brainZReportAutoAnalyzed;

  /// No description provided for @brainZReportProcessSection.
  ///
  /// In tr, this message translates to:
  /// **'📝 GÜNÜ İŞLE'**
  String get brainZReportProcessSection;

  /// No description provided for @brainZReportProcessing.
  ///
  /// In tr, this message translates to:
  /// **'Beyin işliyor…'**
  String get brainZReportProcessing;

  /// No description provided for @brainZReportEmptyNote.
  ///
  /// In tr, this message translates to:
  /// **'İşlemek için önce gününü birkaç cümleyle anlat ya da bir yemek fotoğrafı ekle.'**
  String get brainZReportEmptyNote;

  /// No description provided for @brainZReportNoMetrics.
  ///
  /// In tr, this message translates to:
  /// **'Bu rapordan henüz ölçülebilir bir şey çıkarılamadı. AI beynin indirildiğinde gününü otomatik olarak yapılandırır.'**
  String get brainZReportNoMetrics;

  /// No description provided for @brainZReportResultProcessed.
  ///
  /// In tr, this message translates to:
  /// **'{count} ölçüm beyne işlendi. Günün, alanlar-arası örüntülerin bir parçası oldu.'**
  String brainZReportResultProcessed(Object count);

  /// No description provided for @brainZReportResultRoleTag.
  ///
  /// In tr, this message translates to:
  /// **'BEYİN · İŞLENDİ'**
  String get brainZReportResultRoleTag;

  /// No description provided for @brainZReportNeedsConfirmation.
  ///
  /// In tr, this message translates to:
  /// **'Şu metrikler onay bekliyor (çift sayım şüphesi): {metrics}.'**
  String brainZReportNeedsConfirmation(Object metrics);

  /// No description provided for @brainZReportTranscriptHint.
  ///
  /// In tr, this message translates to:
  /// **'Bugün ne yaptın? Örn. \"2 litre su içtim, 8 bin adım attım, akşam 30 dakika yürüdüm…\"'**
  String get brainZReportTranscriptHint;

  /// No description provided for @brainZReportTranscribing.
  ///
  /// In tr, this message translates to:
  /// **'Çözümleniyor…'**
  String get brainZReportTranscribing;

  /// No description provided for @brainZReportStopRecording.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı durdur'**
  String get brainZReportStopRecording;

  /// No description provided for @brainZReportStartRecording.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı başlat'**
  String get brainZReportStartRecording;

  /// No description provided for @brainZReportRecordingPulse.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor'**
  String get brainZReportRecordingPulse;

  /// No description provided for @brainZReportDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Yakalanan veriler cihazında kalır. Öneriler bilgilendirme amaçlıdır; teşhis/yatırım tavsiyesi değildir.'**
  String get brainZReportDisclaimer;

  /// No description provided for @brainCycleOptInQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Regl / döngü takip etmek ister misin?'**
  String get brainCycleOptInQuestion;

  /// No description provided for @brainCycleOptInPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Tamamen cihazında kalır, dışarı çıkmaz. İstediğin an kapatır ve tüm veriyi silebilirsin.'**
  String get brainCycleOptInPrivacy;

  /// No description provided for @brainCycleOptInYes.
  ///
  /// In tr, this message translates to:
  /// **'Evet, kur'**
  String get brainCycleOptInYes;

  /// No description provided for @brainCycleOptInNo.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get brainCycleOptInNo;

  /// No description provided for @brainCycleOptInSkip.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik atla'**
  String get brainCycleOptInSkip;

  /// No description provided for @brainCycleSetupTitle.
  ///
  /// In tr, this message translates to:
  /// **'DÖNGÜ KURULUMU'**
  String get brainCycleSetupTitle;

  /// No description provided for @brainCycleAvgLength.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama döngü uzunluğu'**
  String get brainCycleAvgLength;

  /// No description provided for @brainCycleLastPeriodStart.
  ///
  /// In tr, this message translates to:
  /// **'Son adet başlangıcı'**
  String get brainCycleLastPeriodStart;

  /// No description provided for @brainCycleRegularityLabel.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlilik'**
  String get brainCycleRegularityLabel;

  /// No description provided for @brainCycleStatusOptional.
  ///
  /// In tr, this message translates to:
  /// **'Durum (opsiyonel)'**
  String get brainCycleStatusOptional;

  /// No description provided for @brainCycleClear.
  ///
  /// In tr, this message translates to:
  /// **'temizle'**
  String get brainCycleClear;

  /// No description provided for @brainCycleSaving.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor…'**
  String get brainCycleSaving;

  /// No description provided for @brainCycleSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get brainCycleSave;

  /// No description provided for @brainCycleStepperDays.
  ///
  /// In tr, this message translates to:
  /// **'{value} gün'**
  String brainCycleStepperDays(Object value);

  /// No description provided for @brainCycleChange.
  ///
  /// In tr, this message translates to:
  /// **'değiştir'**
  String get brainCycleChange;

  /// No description provided for @brainCycleTodaysPhase.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNKÜ FAZ'**
  String get brainCycleTodaysPhase;

  /// No description provided for @brainCycleEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get brainCycleEdit;

  /// No description provided for @brainCycleLengthRow.
  ///
  /// In tr, this message translates to:
  /// **'Döngü uzunluğu'**
  String get brainCycleLengthRow;

  /// No description provided for @brainCycleLengthDaysValue.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün'**
  String brainCycleLengthDaysValue(Object count);

  /// No description provided for @brainCycleStatusRow.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get brainCycleStatusRow;

  /// No description provided for @brainMoodErrorRead.
  ///
  /// In tr, this message translates to:
  /// **'Şu an okunamadı. Verilerin cihazda güvende.'**
  String get brainMoodErrorRead;

  /// No description provided for @brainMoodRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get brainMoodRetry;

  /// No description provided for @brainMoodTodayLabel.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜN'**
  String get brainMoodTodayLabel;

  /// No description provided for @brainMoodEditLink.
  ///
  /// In tr, this message translates to:
  /// **'düzenle'**
  String get brainMoodEditLink;

  /// No description provided for @brainMoodRow.
  ///
  /// In tr, this message translates to:
  /// **'Ruh halin'**
  String get brainMoodRow;

  /// No description provided for @brainEnergyRow.
  ///
  /// In tr, this message translates to:
  /// **'Enerji'**
  String get brainEnergyRow;

  /// No description provided for @brainMoodFormTitle.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜN NASILSIN?'**
  String get brainMoodFormTitle;

  /// No description provided for @brainMoodLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ruh hali'**
  String get brainMoodLabel;

  /// No description provided for @brainMoodFactorsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Etkileyen faktörler'**
  String get brainMoodFactorsLabel;

  /// No description provided for @brainMoodFactorsHide.
  ///
  /// In tr, this message translates to:
  /// **'gizle'**
  String get brainMoodFactorsHide;

  /// No description provided for @brainMoodFactorsAdd.
  ///
  /// In tr, this message translates to:
  /// **'ekle'**
  String get brainMoodFactorsAdd;

  /// No description provided for @brainMoodSaving.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor…'**
  String get brainMoodSaving;

  /// No description provided for @brainMoodSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get brainMoodSave;

  /// No description provided for @brainMoodHistoryDisconnected.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanılamadı. Verilerin cihazda güvende.'**
  String get brainMoodHistoryDisconnected;

  /// No description provided for @brainMoodHistoryEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz mood kaydın yok. İlk girişini yap.'**
  String get brainMoodHistoryEmpty;

  /// No description provided for @brainMoodHistoryLast30.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 gün'**
  String get brainMoodHistoryLast30;

  /// No description provided for @brainMoodHistorySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Ruh halin gün gün. Yükseklik = daha iyi.'**
  String get brainMoodHistorySubtitle;

  /// No description provided for @brainMoodHistoryRecentEntries.
  ///
  /// In tr, this message translates to:
  /// **'SON GİRİŞLER'**
  String get brainMoodHistoryRecentEntries;

  /// No description provided for @brainMoodHistoryEntryValue.
  ///
  /// In tr, this message translates to:
  /// **'{mood} · enerji {energy}/5'**
  String brainMoodHistoryEntryValue(Object mood, Object energy);

  /// No description provided for @brainStreakCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut seri'**
  String get brainStreakCurrent;

  /// No description provided for @brainStreakLongest.
  ///
  /// In tr, this message translates to:
  /// **'En uzun'**
  String get brainStreakLongest;

  /// No description provided for @brainStreakRestart.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden başla — en iyin {days} gündü 💪'**
  String brainStreakRestart(Object days);

  /// No description provided for @brainStreakOneDay.
  ///
  /// In tr, this message translates to:
  /// **'1 gün'**
  String get brainStreakOneDay;

  /// No description provided for @brainStreakDays.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün'**
  String brainStreakDays(Object count);

  /// No description provided for @brainStreakFreezeActive.
  ///
  /// In tr, this message translates to:
  /// **'Dondurucu aktif — serin korunuyor'**
  String get brainStreakFreezeActive;

  /// No description provided for @brainStreakHeatmapEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz veri yok. İlk gününü tamamla.'**
  String get brainStreakHeatmapEmpty;

  /// No description provided for @brainStreakLegendCompleted.
  ///
  /// In tr, this message translates to:
  /// **'tamamlandı'**
  String get brainStreakLegendCompleted;

  /// No description provided for @brainStreakLegendSkipped.
  ///
  /// In tr, this message translates to:
  /// **'atlandı'**
  String get brainStreakLegendSkipped;

  /// No description provided for @brainStreakLegendMissed.
  ///
  /// In tr, this message translates to:
  /// **'kaçırıldı'**
  String get brainStreakLegendMissed;

  /// No description provided for @brainStreakBadgeDay.
  ///
  /// In tr, this message translates to:
  /// **'gün'**
  String get brainStreakBadgeDay;

  /// No description provided for @brainDomainAddAction.
  ///
  /// In tr, this message translates to:
  /// **'+ Ekle'**
  String get brainDomainAddAction;

  /// No description provided for @brainDomainTodayLabel.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜN'**
  String get brainDomainTodayLabel;

  /// No description provided for @brainDomainDailySummaryEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için henüz özet yok. Gün ilerledikçe dolacak.'**
  String get brainDomainDailySummaryEmpty;

  /// No description provided for @educationAreaTitle.
  ///
  /// In tr, this message translates to:
  /// **'Alanlar · Eğitim'**
  String get educationAreaTitle;

  /// No description provided for @educationPillToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get educationPillToday;

  /// No description provided for @educationPillCourses.
  ///
  /// In tr, this message translates to:
  /// **'Kurslar'**
  String get educationPillCourses;

  /// No description provided for @educationPillBooks.
  ///
  /// In tr, this message translates to:
  /// **'Kitaplar'**
  String get educationPillBooks;

  /// No description provided for @educationPillPomodoro.
  ///
  /// In tr, this message translates to:
  /// **'Pomodoro'**
  String get educationPillPomodoro;

  /// No description provided for @educationPillPlan.
  ///
  /// In tr, this message translates to:
  /// **'Plan'**
  String get educationPillPlan;

  /// No description provided for @educationPillReview.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirme'**
  String get educationPillReview;

  /// No description provided for @educationAddTaskTemplateChip.
  ///
  /// In tr, this message translates to:
  /// **'+ Görev / Şablon ekle'**
  String get educationAddTaskTemplateChip;

  /// No description provided for @educationHubSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · Görev / Şablon ekle'**
  String get educationHubSheetTitle;

  /// No description provided for @educationHubSheetSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı görev, hazır şablon, veya gelişmiş araçlar.'**
  String get educationHubSheetSubtitle;

  /// No description provided for @educationSectionQuickAdd.
  ///
  /// In tr, this message translates to:
  /// **'HIZLI EKLE'**
  String get educationSectionQuickAdd;

  /// No description provided for @educationHubNewTaskTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni görev'**
  String get educationHubNewTaskTitle;

  /// No description provided for @educationHubNewTaskSub.
  ///
  /// In tr, this message translates to:
  /// **'Kurs, kitap, ödev ekle'**
  String get educationHubNewTaskSub;

  /// No description provided for @educationHubNewBookTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kitap'**
  String get educationHubNewBookTitle;

  /// No description provided for @educationHubNewBookSub.
  ///
  /// In tr, this message translates to:
  /// **'Okuma listesine ekle'**
  String get educationHubNewBookSub;

  /// No description provided for @educationSectionStudyTemplates.
  ///
  /// In tr, this message translates to:
  /// **'ÇALIŞMA ŞABLONLARI'**
  String get educationSectionStudyTemplates;

  /// No description provided for @educationHubPomodoroVariantsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Pomodoro varyantları'**
  String get educationHubPomodoroVariantsTitle;

  /// No description provided for @educationHubPomodoroVariantsSub.
  ///
  /// In tr, this message translates to:
  /// **'Klasik 25/5, 52/17, 90 dk · 5 farklı'**
  String get educationHubPomodoroVariantsSub;

  /// No description provided for @educationHubStudyTechniquesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma teknikleri'**
  String get educationHubStudyTechniquesTitle;

  /// No description provided for @educationHubStudyTechniquesSub.
  ///
  /// In tr, this message translates to:
  /// **'Spaced rep, Active recall, Feynman'**
  String get educationHubStudyTechniquesSub;

  /// No description provided for @educationSectionAdvancedTools.
  ///
  /// In tr, this message translates to:
  /// **'GELİŞMİŞ ARAÇLAR'**
  String get educationSectionAdvancedTools;

  /// No description provided for @educationHubWeeklyPlanningTitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık planlama'**
  String get educationHubWeeklyPlanningTitle;

  /// No description provided for @educationHubWeeklyPlanningSub.
  ///
  /// In tr, this message translates to:
  /// **'12 saat dağılımı'**
  String get educationHubWeeklyPlanningSub;

  /// No description provided for @educationHubWeeklyReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık değerlendirme'**
  String get educationHubWeeklyReviewTitle;

  /// No description provided for @educationHubWeeklyReviewSub.
  ///
  /// In tr, this message translates to:
  /// **'Saat, oturum, ROI özetleri'**
  String get educationHubWeeklyReviewSub;

  /// No description provided for @educationHubRoutineTemplatesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rutin şablonları'**
  String get educationHubRoutineTemplatesTitle;

  /// No description provided for @educationHubRoutineTemplatesSub.
  ///
  /// In tr, this message translates to:
  /// **'Sabah çalışma blokları'**
  String get educationHubRoutineTemplatesSub;

  /// No description provided for @educationHubHistoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get educationHubHistoryTitle;

  /// No description provided for @educationHubHistorySub.
  ///
  /// In tr, this message translates to:
  /// **'Tüm tamamlanmış görevler'**
  String get educationHubHistorySub;

  /// No description provided for @educationHeroThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'BU HAFTA'**
  String get educationHeroThisWeek;

  /// No description provided for @educationHeroStudyLabel.
  ///
  /// In tr, this message translates to:
  /// **'çalışma'**
  String get educationHeroStudyLabel;

  /// No description provided for @educationPomodoroAppBar.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · Pomodoro'**
  String get educationPomodoroAppBar;

  /// No description provided for @educationPomodoroSessionHeadline.
  ///
  /// In tr, this message translates to:
  /// **'{session}. seans · {minutes} dakika kaldı.'**
  String educationPomodoroSessionHeadline(Object session, Object minutes);

  /// No description provided for @educationPomodoroFocusMode.
  ///
  /// In tr, this message translates to:
  /// **'odak modu'**
  String get educationPomodoroFocusMode;

  /// No description provided for @educationPomodoroShortBreak.
  ///
  /// In tr, this message translates to:
  /// **'kısa mola'**
  String get educationPomodoroShortBreak;

  /// No description provided for @educationPomodoroLongBreak.
  ///
  /// In tr, this message translates to:
  /// **'uzun mola'**
  String get educationPomodoroLongBreak;

  /// No description provided for @educationPomodoroPause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get educationPomodoroPause;

  /// No description provided for @educationPomodoroResume.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get educationPomodoroResume;

  /// No description provided for @educationPomodoroBreak.
  ///
  /// In tr, this message translates to:
  /// **'Mola'**
  String get educationPomodoroBreak;

  /// No description provided for @educationPomodoroReset.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get educationPomodoroReset;

  /// No description provided for @educationPomodoroTodaySessions.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNKÜ OTURUMLAR'**
  String get educationPomodoroTodaySessions;

  /// No description provided for @educationPomodoroTodayTotalFocus.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü toplam odak'**
  String get educationPomodoroTodayTotalFocus;

  /// No description provided for @educationHistoryAppBar.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · Geçmiş'**
  String get educationHistoryAppBar;

  /// No description provided for @educationHistoryStudyHistory.
  ///
  /// In tr, this message translates to:
  /// **'ÇALIŞMA GEÇMİŞİ'**
  String get educationHistoryStudyHistory;

  /// No description provided for @educationHistorySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlılık ve son haftalar.'**
  String get educationHistorySubtitle;

  /// No description provided for @educationHistoryRecentWeeks.
  ///
  /// In tr, this message translates to:
  /// **'SON HAFTALAR'**
  String get educationHistoryRecentWeeks;

  /// No description provided for @educationHistoryThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu Hafta'**
  String get educationHistoryThisWeek;

  /// No description provided for @educationHistoryLastWeek.
  ///
  /// In tr, this message translates to:
  /// **'Geçen Hafta'**
  String get educationHistoryLastWeek;

  /// No description provided for @educationHistoryTwoWeeksAgo.
  ///
  /// In tr, this message translates to:
  /// **'2 Hafta Önce'**
  String get educationHistoryTwoWeeksAgo;

  /// No description provided for @educationHistoryThreeWeeksAgo.
  ///
  /// In tr, this message translates to:
  /// **'3 Hafta Önce'**
  String get educationHistoryThreeWeeksAgo;

  /// No description provided for @educationHistoryConsistencyHeatmap.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlılık Isı Haritası'**
  String get educationHistoryConsistencyHeatmap;

  /// No description provided for @educationHistoryLast90Days.
  ///
  /// In tr, this message translates to:
  /// **'Son 90 gün'**
  String get educationHistoryLast90Days;

  /// No description provided for @educationRoutineEditorAppBar.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · Program Düzenle'**
  String get educationRoutineEditorAppBar;

  /// No description provided for @educationRoutineEditorNoBlocks.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün için blok yok'**
  String get educationRoutineEditorNoBlocks;

  /// No description provided for @educationRoutineEditorAddBlock.
  ///
  /// In tr, this message translates to:
  /// **'Blok Ekle'**
  String get educationRoutineEditorAddBlock;

  /// No description provided for @educationRoutineEditorNewBlock.
  ///
  /// In tr, this message translates to:
  /// **'YENİ BLOK'**
  String get educationRoutineEditorNewBlock;

  /// No description provided for @educationRoutineEditorAddStudyBlock.
  ///
  /// In tr, this message translates to:
  /// **'Bir çalışma bloku ekle'**
  String get educationRoutineEditorAddStudyBlock;

  /// No description provided for @educationRoutineEditorTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'Başlık (örn. Sabah Çalışması)'**
  String get educationRoutineEditorTitleHint;

  /// No description provided for @educationRoutineEditorStartTime.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç: {time}'**
  String educationRoutineEditorStartTime(Object time);

  /// No description provided for @educationRoutineEditorEndTime.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş: {time}'**
  String educationRoutineEditorEndTime(Object time);

  /// No description provided for @educationRoutineEditorSubjectOptional.
  ///
  /// In tr, this message translates to:
  /// **'Konu (Opsiyonel)'**
  String get educationRoutineEditorSubjectOptional;

  /// No description provided for @educationTaskDetailTitleFallback.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get educationTaskDetailTitleFallback;

  /// No description provided for @educationTaskDetailNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Görev bulunamadı.'**
  String get educationTaskDetailNotFound;

  /// No description provided for @educationTaskDetailNoEstimate.
  ///
  /// In tr, this message translates to:
  /// **'Tahmin yok'**
  String get educationTaskDetailNoEstimate;

  /// No description provided for @educationTaskDetailCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get educationTaskDetailCompleted;

  /// No description provided for @educationTaskDetailInProgress.
  ///
  /// In tr, this message translates to:
  /// **'Devam ediyor'**
  String get educationTaskDetailInProgress;

  /// No description provided for @educationTaskDetailMinutesWorkedToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {minutes} dk çalışıldı'**
  String educationTaskDetailMinutesWorkedToday(Object minutes);

  /// No description provided for @educationTaskDetailProgress.
  ///
  /// In tr, this message translates to:
  /// **'İLERLEME'**
  String get educationTaskDetailProgress;

  /// No description provided for @educationTaskDetailAddSession.
  ///
  /// In tr, this message translates to:
  /// **'ÇALIŞMA OTURUMU EKLE'**
  String get educationTaskDetailAddSession;

  /// No description provided for @educationTaskDetailMinutesHint.
  ///
  /// In tr, this message translates to:
  /// **'Dakika'**
  String get educationTaskDetailMinutesHint;

  /// No description provided for @educationTaskDetailAddSessionButton.
  ///
  /// In tr, this message translates to:
  /// **'Oturum ekle'**
  String get educationTaskDetailAddSessionButton;

  /// No description provided for @educationTaskDetailMarkCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı olarak işaretle'**
  String get educationTaskDetailMarkCompleted;

  /// No description provided for @educationTaskDetailTaskCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Görev tamamlandı'**
  String get educationTaskDetailTaskCompleted;

  /// No description provided for @educationTaskDetailTodayActivity.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNKÜ ETKİNLİK'**
  String get educationTaskDetailTodayActivity;

  /// No description provided for @educationTaskDetailHistoryProgress.
  ///
  /// In tr, this message translates to:
  /// **'{percent}% · {minutes} dk çalışıldı'**
  String educationTaskDetailHistoryProgress(Object percent, Object minutes);

  /// No description provided for @educationTaskDetailSnackSaved.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk · %{percent} kaydedildi'**
  String educationTaskDetailSnackSaved(Object minutes, Object percent);

  /// No description provided for @educationTrackerDetailAppBarFallback.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · Takipçi'**
  String get educationTrackerDetailAppBarFallback;

  /// No description provided for @educationTrackerDetailNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Takipçi bulunamadı.'**
  String get educationTrackerDetailNotFound;

  /// No description provided for @educationTrackerDetailCurrentProgress.
  ///
  /// In tr, this message translates to:
  /// **'GÜNCEL İLERLEME'**
  String get educationTrackerDetailCurrentProgress;

  /// No description provided for @educationTrackerDetailThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get educationTrackerDetailThisWeek;

  /// No description provided for @educationTrackerDetailBehindByMinutes.
  ///
  /// In tr, this message translates to:
  /// **'Hedefin {minutes} dakika gerisinde'**
  String educationTrackerDetailBehindByMinutes(Object minutes);

  /// No description provided for @educationTrackerDetailOnPlan.
  ///
  /// In tr, this message translates to:
  /// **'Plan dahilinde'**
  String get educationTrackerDetailOnPlan;

  /// No description provided for @educationTrackerDetailGoals.
  ///
  /// In tr, this message translates to:
  /// **'HEDEFLER'**
  String get educationTrackerDetailGoals;

  /// No description provided for @educationTrackerDetailWeeklyGoal.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık hedef'**
  String get educationTrackerDetailWeeklyGoal;

  /// No description provided for @educationTrackerDetailMonthlyGoal.
  ///
  /// In tr, this message translates to:
  /// **'Aylık hedef'**
  String get educationTrackerDetailMonthlyGoal;

  /// No description provided for @educationTrackerDetailDeadline.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih'**
  String get educationTrackerDetailDeadline;

  /// No description provided for @educationTrackerDetailHealthScore.
  ///
  /// In tr, this message translates to:
  /// **'TAKİPÇİ SAĞLIK PUANI'**
  String get educationTrackerDetailHealthScore;

  /// No description provided for @educationTrackerDetailScore.
  ///
  /// In tr, this message translates to:
  /// **'Puan: {score}/100'**
  String educationTrackerDetailScore(Object score);

  /// No description provided for @educationTrackerDetailHealthAllGreat.
  ///
  /// In tr, this message translates to:
  /// **'• Her şey harika görünüyor!'**
  String get educationTrackerDetailHealthAllGreat;

  /// No description provided for @educationTrackerDetailHealthLockedScore.
  ///
  /// In tr, this message translates to:
  /// **'Puan: 85/100'**
  String get educationTrackerDetailHealthLockedScore;

  /// No description provided for @educationTrackerDetailHealthLockedReason.
  ///
  /// In tr, this message translates to:
  /// **'• Tutarlı kayıtlar...'**
  String get educationTrackerDetailHealthLockedReason;

  /// No description provided for @educationTrackerDetailForecast.
  ///
  /// In tr, this message translates to:
  /// **'UZUN VADELİ TAHMİN'**
  String get educationTrackerDetailForecast;

  /// No description provided for @educationTrackerDetailForecastLocked.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut tempoda (ort. 140dk/hafta), yıllık hedefinin ~%78\'ine ulaşacaksın.'**
  String get educationTrackerDetailForecastLocked;

  /// No description provided for @educationTrackerDetailAdaptiveSuggestion.
  ///
  /// In tr, this message translates to:
  /// **'Uyarlanabilir hedef önerisi'**
  String get educationTrackerDetailAdaptiveSuggestion;

  /// No description provided for @educationTrackerDetailCrushingGoal.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık hedefini eziyorsun ({percent}%)! Hedefi %10 artıralım mı?'**
  String educationTrackerDetailCrushingGoal(Object percent);

  /// No description provided for @educationTrackerDetailApply.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get educationTrackerDetailApply;

  /// No description provided for @educationTrackerDetailAddToTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarınki plana ekle (+30dk)'**
  String get educationTrackerDetailAddToTomorrow;

  /// No description provided for @educationTrackerDetailAddToWeeklyPackage.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık pakete ekle'**
  String get educationTrackerDetailAddToWeeklyPackage;

  /// No description provided for @educationWeeklyReviewAppBar.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · Haftalık Değerlendirme'**
  String get educationWeeklyReviewAppBar;

  /// No description provided for @educationWeeklyReviewExporting.
  ///
  /// In tr, this message translates to:
  /// **'Rapor dışa aktarılıyor...'**
  String get educationWeeklyReviewExporting;

  /// No description provided for @educationWeeklyReviewError.
  ///
  /// In tr, this message translates to:
  /// **'Hata: {error}'**
  String educationWeeklyReviewError(Object error);

  /// No description provided for @educationWeeklyReviewThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'BU HAFTA'**
  String get educationWeeklyReviewThisWeek;

  /// No description provided for @educationWeeklyReviewSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık performansın.'**
  String get educationWeeklyReviewSubtitle;

  /// No description provided for @educationWeeklyReviewWeeklyPerformance.
  ///
  /// In tr, this message translates to:
  /// **'HAFTALIK PERFORMANS'**
  String get educationWeeklyReviewWeeklyPerformance;

  /// No description provided for @educationWeeklyReviewStudyTotal.
  ///
  /// In tr, this message translates to:
  /// **'{hours} çalışma'**
  String educationWeeklyReviewStudyTotal(Object hours);

  /// No description provided for @educationWeeklyReviewGoalsCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta hedeflerinin %{score}\'ini tamamladın.'**
  String educationWeeklyReviewGoalsCompleted(Object score);

  /// No description provided for @educationWeeklyReviewBySubject.
  ///
  /// In tr, this message translates to:
  /// **'KONU BAZINDA'**
  String get educationWeeklyReviewBySubject;

  /// No description provided for @educationWeeklyReviewAiCoachTag.
  ///
  /// In tr, this message translates to:
  /// **'AI KOÇ · GELECEK HAFTA'**
  String get educationWeeklyReviewAiCoachTag;

  /// No description provided for @educationWeeklyReviewAutoAdjustGoals.
  ///
  /// In tr, this message translates to:
  /// **'Hedefleri Otomatik Ayarla'**
  String get educationWeeklyReviewAutoAdjustGoals;

  /// No description provided for @educationAnalyticsAppBar.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · Analytics'**
  String get educationAnalyticsAppBar;

  /// No description provided for @educationAnalyticsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'30 günün haritası.'**
  String get educationAnalyticsSubtitle;

  /// No description provided for @educationAnalyticsKpiTotalHours.
  ///
  /// In tr, this message translates to:
  /// **'Toplam saat'**
  String get educationAnalyticsKpiTotalHours;

  /// No description provided for @educationAnalyticsKpiStreak.
  ///
  /// In tr, this message translates to:
  /// **'Streak'**
  String get educationAnalyticsKpiStreak;

  /// No description provided for @educationAnalyticsKpiFocusPercent.
  ///
  /// In tr, this message translates to:
  /// **'Odak %'**
  String get educationAnalyticsKpiFocusPercent;

  /// No description provided for @educationAnalyticsDailyHours.
  ///
  /// In tr, this message translates to:
  /// **'SON 30 GÜN · GÜNLÜK SAAT'**
  String get educationAnalyticsDailyHours;

  /// No description provided for @educationAnalyticsLegendLow.
  ///
  /// In tr, this message translates to:
  /// **'az'**
  String get educationAnalyticsLegendLow;

  /// No description provided for @educationAnalyticsLegendHigh.
  ///
  /// In tr, this message translates to:
  /// **'çok'**
  String get educationAnalyticsLegendHigh;

  /// No description provided for @educationAnalyticsLegendToday.
  ///
  /// In tr, this message translates to:
  /// **'bugün'**
  String get educationAnalyticsLegendToday;

  /// No description provided for @educationAnalyticsFocusByHour.
  ///
  /// In tr, this message translates to:
  /// **'SAATE GÖRE ODAK YOĞUNLUĞU'**
  String get educationAnalyticsFocusByHour;

  /// No description provided for @educationAnalyticsSubjectDistribution.
  ///
  /// In tr, this message translates to:
  /// **'KONU DAĞILIMI'**
  String get educationAnalyticsSubjectDistribution;

  /// No description provided for @educationAnalyticsFootnote.
  ///
  /// In tr, this message translates to:
  /// **'Odak %, pomodoro içi kesinti ve telefon kullanımına bakar. Saat-yoğunluğu son 90g rolling.'**
  String get educationAnalyticsFootnote;

  /// No description provided for @educationWeeklyPlanAppBar.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · Haftalık Plan'**
  String get educationWeeklyPlanAppBar;

  /// No description provided for @educationWeeklyPlanGoalLabel.
  ///
  /// In tr, this message translates to:
  /// **'HAFTALIK HEDEF'**
  String get educationWeeklyPlanGoalLabel;

  /// No description provided for @educationWeeklyPlanSetGoal.
  ///
  /// In tr, this message translates to:
  /// **'Hedefini belirle.'**
  String get educationWeeklyPlanSetGoal;

  /// No description provided for @educationWeeklyPlanTotalHours.
  ///
  /// In tr, this message translates to:
  /// **'Toplam haftalık saat'**
  String get educationWeeklyPlanTotalHours;

  /// No description provided for @educationWeeklyPlanAllocate.
  ///
  /// In tr, this message translates to:
  /// **'ZAMAN AYIR'**
  String get educationWeeklyPlanAllocate;

  /// No description provided for @educationWeeklyPlanDistribute.
  ///
  /// In tr, this message translates to:
  /// **'Hedef saatlerini aktif derslere dağıt.'**
  String get educationWeeklyPlanDistribute;

  /// No description provided for @educationWeeklyPlanNoCourses.
  ///
  /// In tr, this message translates to:
  /// **'Planlanacak ders yok.'**
  String get educationWeeklyPlanNoCourses;

  /// No description provided for @educationWeeklyPlanSave.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık Planı Kaydet'**
  String get educationWeeklyPlanSave;

  /// No description provided for @educationWeeklyPlanSaved.
  ///
  /// In tr, this message translates to:
  /// **'Plan kaydedildi!'**
  String get educationWeeklyPlanSaved;

  /// No description provided for @financePillToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get financePillToday;

  /// No description provided for @financePillPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portföy'**
  String get financePillPortfolio;

  /// No description provided for @financePillBudget.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe'**
  String get financePillBudget;

  /// No description provided for @financePillGoals.
  ///
  /// In tr, this message translates to:
  /// **'Hedefler'**
  String get financePillGoals;

  /// No description provided for @financePillSubscriptions.
  ///
  /// In tr, this message translates to:
  /// **'Abonelikler'**
  String get financePillSubscriptions;

  /// No description provided for @financePillNews.
  ///
  /// In tr, this message translates to:
  /// **'Haberler'**
  String get financePillNews;

  /// No description provided for @financeTopBarHome.
  ///
  /// In tr, this message translates to:
  /// **'Alanlar · Finans'**
  String get financeTopBarHome;

  /// No description provided for @financeTopBarPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Finans · Portföy'**
  String get financeTopBarPortfolio;

  /// No description provided for @financeTopBarBudget.
  ///
  /// In tr, this message translates to:
  /// **'Finans · Bütçe'**
  String get financeTopBarBudget;

  /// No description provided for @financeTopBarGoals.
  ///
  /// In tr, this message translates to:
  /// **'Finans · Hedefler'**
  String get financeTopBarGoals;

  /// No description provided for @financeTopBarNews.
  ///
  /// In tr, this message translates to:
  /// **'Finans · Haberler'**
  String get financeTopBarNews;

  /// No description provided for @financeTopBarNewEntry.
  ///
  /// In tr, this message translates to:
  /// **'Finans · Yeni işlem'**
  String get financeTopBarNewEntry;

  /// No description provided for @financeRoleTagFinance.
  ///
  /// In tr, this message translates to:
  /// **'FİNANS'**
  String get financeRoleTagFinance;

  /// No description provided for @financeRoleTagPlanner.
  ///
  /// In tr, this message translates to:
  /// **'PLANLAYICI'**
  String get financeRoleTagPlanner;

  /// No description provided for @financeRoleTagGuide.
  ///
  /// In tr, this message translates to:
  /// **'REHBER'**
  String get financeRoleTagGuide;

  /// No description provided for @financeRoleTagCommentator.
  ///
  /// In tr, this message translates to:
  /// **'YORUMCU'**
  String get financeRoleTagCommentator;

  /// No description provided for @financeAddTransactionTemplateChip.
  ///
  /// In tr, this message translates to:
  /// **'+ İşlem / Şablon ekle'**
  String get financeAddTransactionTemplateChip;

  /// No description provided for @financeHubSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Finans · İşlem / Şablon ekle'**
  String get financeHubSheetTitle;

  /// No description provided for @financeHubSheetSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı işlem, hazır finansal şablon, veya yönetim.'**
  String get financeHubSheetSubtitle;

  /// No description provided for @financeSectionQuickTransaction.
  ///
  /// In tr, this message translates to:
  /// **'HIZLI İŞLEM'**
  String get financeSectionQuickTransaction;

  /// No description provided for @financeHubQuickEntryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı işlem girişi'**
  String get financeHubQuickEntryTitle;

  /// No description provided for @financeHubQuickEntrySub.
  ///
  /// In tr, this message translates to:
  /// **'Gelir, gider, transfer · tek formda'**
  String get financeHubQuickEntrySub;

  /// No description provided for @financeSectionFinanceTemplates.
  ///
  /// In tr, this message translates to:
  /// **'FİNANS ŞABLONLARI'**
  String get financeSectionFinanceTemplates;

  /// No description provided for @financeHubBudgetSystemsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe sistemleri'**
  String get financeHubBudgetSystemsTitle;

  /// No description provided for @financeHubBudgetSystemsSub.
  ///
  /// In tr, this message translates to:
  /// **'50/30/20, Zero-based, Envelope · 4 sistem'**
  String get financeHubBudgetSystemsSub;

  /// No description provided for @financeHubInvestmentStrategiesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yatırım stratejileri'**
  String get financeHubInvestmentStrategiesTitle;

  /// No description provided for @financeHubInvestmentStrategiesSub.
  ///
  /// In tr, this message translates to:
  /// **'DCA, 3-Fund, 60/40, All Weather, FIRE'**
  String get financeHubInvestmentStrategiesSub;

  /// No description provided for @financeHubDebtPlansTitle.
  ///
  /// In tr, this message translates to:
  /// **'Borç ödeme planları'**
  String get financeHubDebtPlansTitle;

  /// No description provided for @financeHubDebtPlansSub.
  ///
  /// In tr, this message translates to:
  /// **'Snowball, Avalanche, Birleştirme'**
  String get financeHubDebtPlansSub;

  /// No description provided for @financeSectionManagement.
  ///
  /// In tr, this message translates to:
  /// **'YÖNETİM'**
  String get financeSectionManagement;

  /// No description provided for @financeHubPortfolioMgmtTitle.
  ///
  /// In tr, this message translates to:
  /// **'Portföy yönetimi'**
  String get financeHubPortfolioMgmtTitle;

  /// No description provided for @financeHubPortfolioMgmtSub.
  ///
  /// In tr, this message translates to:
  /// **'Varlık dağılımı'**
  String get financeHubPortfolioMgmtSub;

  /// No description provided for @financeHubBudgetSub.
  ///
  /// In tr, this message translates to:
  /// **'Kategori limitleri'**
  String get financeHubBudgetSub;

  /// No description provided for @financeHubGoalsSub.
  ///
  /// In tr, this message translates to:
  /// **'Acil fon, ev, tatil'**
  String get financeHubGoalsSub;

  /// No description provided for @financeHubSubscriptionsSub.
  ///
  /// In tr, this message translates to:
  /// **'Aktif + kullanılmayanları gör'**
  String get financeHubSubscriptionsSub;

  /// No description provided for @financeHubNewsSub.
  ///
  /// In tr, this message translates to:
  /// **'Piyasa + portföy'**
  String get financeHubNewsSub;

  /// No description provided for @financeHubRulesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik kategori kuralları'**
  String get financeHubRulesTitle;

  /// No description provided for @financeHubRulesSub.
  ///
  /// In tr, this message translates to:
  /// **'Merchant → kategori'**
  String get financeHubRulesSub;

  /// No description provided for @financeHeroNetWorthLabel.
  ///
  /// In tr, this message translates to:
  /// **'NET DEĞER'**
  String get financeHeroNetWorthLabel;

  /// No description provided for @financeEntryAddIncomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gelir Ekle'**
  String get financeEntryAddIncomeTitle;

  /// No description provided for @financeEntryAddExpenseTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gider Ekle'**
  String get financeEntryAddExpenseTitle;

  /// No description provided for @financeEntryAddSavingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tasarruf Ekle'**
  String get financeEntryAddSavingsTitle;

  /// No description provided for @financeEntryDefaultTitle.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get financeEntryDefaultTitle;

  /// No description provided for @financeEntryNounIncome.
  ///
  /// In tr, this message translates to:
  /// **'Gelir'**
  String get financeEntryNounIncome;

  /// No description provided for @financeEntryNounExpense.
  ///
  /// In tr, this message translates to:
  /// **'Gider'**
  String get financeEntryNounExpense;

  /// No description provided for @financeEntryNounSavings.
  ///
  /// In tr, this message translates to:
  /// **'Tasarruf'**
  String get financeEntryNounSavings;

  /// No description provided for @financeEntryNounRecord.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt'**
  String get financeEntryNounRecord;

  /// No description provided for @financeEntryTodaysTotal.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün toplamı'**
  String get financeEntryTodaysTotal;

  /// No description provided for @financeEntryAmountLabel.
  ///
  /// In tr, this message translates to:
  /// **'TUTAR'**
  String get financeEntryAmountLabel;

  /// No description provided for @financeEntryCategoryLabel.
  ///
  /// In tr, this message translates to:
  /// **'KATEGORİ'**
  String get financeEntryCategoryLabel;

  /// No description provided for @financeEntryTargetInvestmentLabel.
  ///
  /// In tr, this message translates to:
  /// **'HEDEF YATIRIM'**
  String get financeEntryTargetInvestmentLabel;

  /// No description provided for @financeEntryNoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Not (opsiyonel)'**
  String get financeEntryNoteHint;

  /// No description provided for @financeEntrySaveButton.
  ///
  /// In tr, this message translates to:
  /// **'{noun}i kaydet'**
  String financeEntrySaveButton(Object noun);

  /// No description provided for @financeEntryTodaysRecords.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNKÜ {noun} KAYITLARI'**
  String financeEntryTodaysRecords(Object noun);

  /// No description provided for @financeEntryInvalidAmountSnack.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir tutar gir'**
  String get financeEntryInvalidAmountSnack;

  /// No description provided for @financeQuickSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'İşlemi kaydet'**
  String get financeQuickSaveButton;

  /// No description provided for @financeQuickSegmentExpense.
  ///
  /// In tr, this message translates to:
  /// **'Gider'**
  String get financeQuickSegmentExpense;

  /// No description provided for @financeQuickSegmentIncome.
  ///
  /// In tr, this message translates to:
  /// **'Gelir'**
  String get financeQuickSegmentIncome;

  /// No description provided for @financeQuickSegmentTransfer.
  ///
  /// In tr, this message translates to:
  /// **'Transfer'**
  String get financeQuickSegmentTransfer;

  /// No description provided for @financeQuickFieldDescription.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get financeQuickFieldDescription;

  /// No description provided for @financeQuickFieldDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get financeQuickFieldDate;

  /// No description provided for @financeQuickFieldAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap'**
  String get financeQuickFieldAccount;

  /// No description provided for @financeQuickFieldTag.
  ///
  /// In tr, this message translates to:
  /// **'Etiket'**
  String get financeQuickFieldTag;

  /// No description provided for @financeQuickAddTagPlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'+ etiket ekle'**
  String get financeQuickAddTagPlaceholder;

  /// No description provided for @financeQuickCategoryLabel.
  ///
  /// In tr, this message translates to:
  /// **'KATEGORİ'**
  String get financeQuickCategoryLabel;

  /// No description provided for @financeCategoryGroceries.
  ///
  /// In tr, this message translates to:
  /// **'Market'**
  String get financeCategoryGroceries;

  /// No description provided for @financeCategoryFood.
  ///
  /// In tr, this message translates to:
  /// **'Yemek'**
  String get financeCategoryFood;

  /// No description provided for @financeCategoryTransport.
  ///
  /// In tr, this message translates to:
  /// **'Ulaşım'**
  String get financeCategoryTransport;

  /// No description provided for @financeCategoryBills.
  ///
  /// In tr, this message translates to:
  /// **'Faturalar'**
  String get financeCategoryBills;

  /// No description provided for @financeCategoryHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get financeCategoryHealth;

  /// No description provided for @financeCategoryEntertainment.
  ///
  /// In tr, this message translates to:
  /// **'Eğlence'**
  String get financeCategoryEntertainment;

  /// No description provided for @financeCategoryEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get financeCategoryEducation;

  /// No description provided for @financeCategoryOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get financeCategoryOther;

  /// No description provided for @financeQuickAiCategorized.
  ///
  /// In tr, this message translates to:
  /// **'\"Market\" kategorisi olarak işaretledim.'**
  String get financeQuickAiCategorized;

  /// No description provided for @financeQuickAiCategorizedDetail.
  ///
  /// In tr, this message translates to:
  /// **'Konum + tutar + saat → Migros marketi pattern\'iyle eşleşti. Yanlışsa aşağıdan değiştir.'**
  String get financeQuickAiCategorizedDetail;

  /// No description provided for @financeBudgetSectionCategories.
  ///
  /// In tr, this message translates to:
  /// **'KATEGORİLER'**
  String get financeBudgetSectionCategories;

  /// No description provided for @financeBudgetSectionFixedExpenses.
  ///
  /// In tr, this message translates to:
  /// **'SABİT HARCAMALAR (otomatik)'**
  String get financeBudgetSectionFixedExpenses;

  /// No description provided for @financeRulesBackLabel.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get financeRulesBackLabel;

  /// No description provided for @financeRulesNewRuleLink.
  ///
  /// In tr, this message translates to:
  /// **'+ Yeni kural'**
  String get financeRulesNewRuleLink;

  /// No description provided for @financeRulesHeroTitle.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik kategori\nkuralları.'**
  String get financeRulesHeroTitle;

  /// No description provided for @financeRulesActiveCountLabel.
  ///
  /// In tr, this message translates to:
  /// **'AUTO-KATEGORİ KURALLARI · {count} AKTİF'**
  String financeRulesActiveCountLabel(Object count);

  /// No description provided for @financeRulesHeroSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'\"İşlem geldiğinde sırayla bu kurallara bakar; ilk eşleşen kategori atanır.\"'**
  String get financeRulesHeroSubtitle;

  /// No description provided for @financeRulesStatActive.
  ///
  /// In tr, this message translates to:
  /// **'aktif kural'**
  String get financeRulesStatActive;

  /// No description provided for @financeRulesStatTotal.
  ///
  /// In tr, this message translates to:
  /// **'toplam kural'**
  String get financeRulesStatTotal;

  /// No description provided for @financeRulesStatAccuracy.
  ///
  /// In tr, this message translates to:
  /// **'doğruluk oranı'**
  String get financeRulesStatAccuracy;

  /// No description provided for @financeRulesDeletedSnack.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" kuralı silindi'**
  String financeRulesDeletedSnack(Object name);

  /// No description provided for @financeRulesFooterNote.
  ///
  /// In tr, this message translates to:
  /// **'Kurallar sırayla işler. Eşleşme olmazsa AI kategori önerir — onayla ya da düzelt, sonraki sefer öğrenir.'**
  String get financeRulesFooterNote;

  /// No description provided for @financeRulesDismissDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get financeRulesDismissDelete;

  /// No description provided for @financeRulesPriorityLabel.
  ///
  /// In tr, this message translates to:
  /// **'öncelik {priority}'**
  String financeRulesPriorityLabel(Object priority);

  /// No description provided for @financeRulesEmptyState.
  ///
  /// In tr, this message translates to:
  /// **'\"Henüz kural yok. Bir tane ekle, gelecekteki işlemler otomatik kategorize olsun.\"'**
  String get financeRulesEmptyState;

  /// No description provided for @financeRulesCreateFirstButton.
  ///
  /// In tr, this message translates to:
  /// **'+ İlk kuralı oluştur'**
  String get financeRulesCreateFirstButton;

  /// No description provided for @financeRulesEditorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kural.'**
  String get financeRulesEditorTitle;

  /// No description provided for @financeRulesEditorSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'\"Bir koşul yaz, hedef kategoriyi seç. İlk işlemde test ederim.\"'**
  String get financeRulesEditorSubtitle;

  /// No description provided for @financeRulesEditorIfLabel.
  ///
  /// In tr, this message translates to:
  /// **'EĞER'**
  String get financeRulesEditorIfLabel;

  /// No description provided for @financeRulesFieldDescription.
  ///
  /// In tr, this message translates to:
  /// **'açıklama'**
  String get financeRulesFieldDescription;

  /// No description provided for @financeRulesFieldAmount.
  ///
  /// In tr, this message translates to:
  /// **'tutar'**
  String get financeRulesFieldAmount;

  /// No description provided for @financeRulesFieldAccount.
  ///
  /// In tr, this message translates to:
  /// **'hesap'**
  String get financeRulesFieldAccount;

  /// No description provided for @financeRulesContainsLabel.
  ///
  /// In tr, this message translates to:
  /// **'İÇERİYORSA'**
  String get financeRulesContainsLabel;

  /// No description provided for @financeRulesValueHint.
  ///
  /// In tr, this message translates to:
  /// **'starbucks, kahve dünyası'**
  String get financeRulesValueHint;

  /// No description provided for @financeRulesAssignCategoryLabel.
  ///
  /// In tr, this message translates to:
  /// **'KATEGORİ ATA'**
  String get financeRulesAssignCategoryLabel;

  /// No description provided for @financeRulesCategoryHint.
  ///
  /// In tr, this message translates to:
  /// **'cafes'**
  String get financeRulesCategoryHint;

  /// No description provided for @financeRulesApplyNote.
  ///
  /// In tr, this message translates to:
  /// **'\"Bu kuralı son 30 gün işlemine uygulayacağım — eşleşenler otomatik kategorize olur.\"'**
  String get financeRulesApplyNote;

  /// No description provided for @financeRulesCancelButton.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get financeRulesCancelButton;

  /// No description provided for @financeRulesSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kuralı kaydet'**
  String get financeRulesSaveButton;

  /// No description provided for @financeGoalsSectionActive.
  ///
  /// In tr, this message translates to:
  /// **'AKTİF HEDEFLER'**
  String get financeGoalsSectionActive;

  /// No description provided for @financeGoalsSectionCompleted.
  ///
  /// In tr, this message translates to:
  /// **'TAMAMLANAN'**
  String get financeGoalsSectionCompleted;

  /// No description provided for @financeGoalsHeaderLabel.
  ///
  /// In tr, this message translates to:
  /// **'TOPLAM HEDEF İLERLEMESİ'**
  String get financeGoalsHeaderLabel;

  /// No description provided for @financeNewsSectionMarketSummary.
  ///
  /// In tr, this message translates to:
  /// **'PİYASA ÖZETİ'**
  String get financeNewsSectionMarketSummary;

  /// No description provided for @financeNewsHeroTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün başlıkları.'**
  String get financeNewsHeroTitle;

  /// No description provided for @financeNewsEmptyState.
  ///
  /// In tr, this message translates to:
  /// **'Haber yok.'**
  String get financeNewsEmptyState;

  /// No description provided for @financeNewsErrorPrefix.
  ///
  /// In tr, this message translates to:
  /// **'Hata: {error}'**
  String financeNewsErrorPrefix(Object error);

  /// No description provided for @financeNewsSentimentPositive.
  ///
  /// In tr, this message translates to:
  /// **'Yükseliş'**
  String get financeNewsSentimentPositive;

  /// No description provided for @financeNewsSentimentNegative.
  ///
  /// In tr, this message translates to:
  /// **'Düşüş'**
  String get financeNewsSentimentNegative;

  /// No description provided for @financeNewsSentimentNeutral.
  ///
  /// In tr, this message translates to:
  /// **'Nötr'**
  String get financeNewsSentimentNeutral;

  /// No description provided for @financePortfolioSectionAllocation.
  ///
  /// In tr, this message translates to:
  /// **'TAHSİSAT'**
  String get financePortfolioSectionAllocation;

  /// No description provided for @financePortfolioSectionHoldings.
  ///
  /// In tr, this message translates to:
  /// **'POZİSYONLAR'**
  String get financePortfolioSectionHoldings;

  /// No description provided for @financePortfolioSectionMonthlySummary.
  ///
  /// In tr, this message translates to:
  /// **'AYLIK ÖZET'**
  String get financePortfolioSectionMonthlySummary;

  /// No description provided for @financePortfolioNetWorthLabel.
  ///
  /// In tr, this message translates to:
  /// **'NET DEĞER'**
  String get financePortfolioNetWorthLabel;

  /// No description provided for @financePortfolioLast30Days.
  ///
  /// In tr, this message translates to:
  /// **'son 30 gün'**
  String get financePortfolioLast30Days;

  /// No description provided for @financeSubsBackLabel.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get financeSubsBackLabel;

  /// No description provided for @financeSubsAddButton.
  ///
  /// In tr, this message translates to:
  /// **'+ Abonelik ekle'**
  String get financeSubsAddButton;

  /// No description provided for @financeSubsCancelBothLink.
  ///
  /// In tr, this message translates to:
  /// **'İkisini de iptal et →'**
  String get financeSubsCancelBothLink;

  /// No description provided for @financeSubsFooterNote.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım verisi, kayıtlı banka ekstresi + uygulama açılım sıklığıyla hesaplanır.'**
  String get financeSubsFooterNote;

  /// No description provided for @financeSubsUnusedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılmıyor'**
  String get financeSubsUnusedBadge;

  /// No description provided for @healthTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Alanlar · Sağlık'**
  String get healthTopBarLabel;

  /// No description provided for @healthPillToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get healthPillToday;

  /// No description provided for @healthPillTraining.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman'**
  String get healthPillTraining;

  /// No description provided for @healthPillNutrition.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme'**
  String get healthPillNutrition;

  /// No description provided for @healthPillSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get healthPillSleep;

  /// No description provided for @healthPillStress.
  ///
  /// In tr, this message translates to:
  /// **'Stres'**
  String get healthPillStress;

  /// No description provided for @healthPillMedication.
  ///
  /// In tr, this message translates to:
  /// **'İlaç'**
  String get healthPillMedication;

  /// No description provided for @healthPillMeasurement.
  ///
  /// In tr, this message translates to:
  /// **'Ölçüm'**
  String get healthPillMeasurement;

  /// No description provided for @healthPillBloodwork.
  ///
  /// In tr, this message translates to:
  /// **'Kan tahlili'**
  String get healthPillBloodwork;

  /// No description provided for @healthAddRoutineLog.
  ///
  /// In tr, this message translates to:
  /// **'+ Rutin / log ekle'**
  String get healthAddRoutineLog;

  /// No description provided for @healthStressNowLevel.
  ///
  /// In tr, this message translates to:
  /// **'ŞU AN STRES SEVİYESİ'**
  String get healthStressNowLevel;

  /// No description provided for @healthStressCalm.
  ///
  /// In tr, this message translates to:
  /// **'Sakin'**
  String get healthStressCalm;

  /// No description provided for @healthStressVeryHigh.
  ///
  /// In tr, this message translates to:
  /// **'Çok yüksek'**
  String get healthStressVeryHigh;

  /// No description provided for @healthStressSaveNow.
  ///
  /// In tr, this message translates to:
  /// **'Şu an kaydet'**
  String get healthStressSaveNow;

  /// No description provided for @healthLast24Hours.
  ///
  /// In tr, this message translates to:
  /// **'SON 24 SAAT'**
  String get healthLast24Hours;

  /// No description provided for @healthStressLevelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Stres seviyesi'**
  String get healthStressLevelLabel;

  /// No description provided for @healthStressSavedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Stres {level}/10 kaydedildi'**
  String healthStressSavedSnack(Object level);

  /// No description provided for @healthNewMeasurement.
  ///
  /// In tr, this message translates to:
  /// **'YENİ ÖLÇÜM'**
  String get healthNewMeasurement;

  /// No description provided for @healthMeasurementType.
  ///
  /// In tr, this message translates to:
  /// **'Ölçüm tipi'**
  String get healthMeasurementType;

  /// No description provided for @healthMeasureWeight.
  ///
  /// In tr, this message translates to:
  /// **'Kilo (kg)'**
  String get healthMeasureWeight;

  /// No description provided for @healthMeasureBodyFat.
  ///
  /// In tr, this message translates to:
  /// **'Yağ yüzdesi (%)'**
  String get healthMeasureBodyFat;

  /// No description provided for @healthMeasureWaist.
  ///
  /// In tr, this message translates to:
  /// **'Bel (cm)'**
  String get healthMeasureWaist;

  /// No description provided for @healthMeasureHip.
  ///
  /// In tr, this message translates to:
  /// **'Kalça (cm)'**
  String get healthMeasureHip;

  /// No description provided for @healthMeasureChest.
  ///
  /// In tr, this message translates to:
  /// **'Göğüs (cm)'**
  String get healthMeasureChest;

  /// No description provided for @healthMeasureArm.
  ///
  /// In tr, this message translates to:
  /// **'Kol (cm)'**
  String get healthMeasureArm;

  /// No description provided for @healthValueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Değer'**
  String get healthValueLabel;

  /// No description provided for @healthValueHintExample.
  ///
  /// In tr, this message translates to:
  /// **'örn. 75.5'**
  String get healthValueHintExample;

  /// No description provided for @healthSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get healthSaveButton;

  /// No description provided for @healthRecentMeasurements.
  ///
  /// In tr, this message translates to:
  /// **'SON ÖLÇÜMLER'**
  String get healthRecentMeasurements;

  /// No description provided for @healthMeasurementSavedSnack.
  ///
  /// In tr, this message translates to:
  /// **'{type}: {value} kaydedildi'**
  String healthMeasurementSavedSnack(Object type, Object value);

  /// No description provided for @healthHubSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · Rutin / log ekle'**
  String get healthHubSheetTitle;

  /// No description provided for @healthHubSheetSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı log, hazır şablon, veya yönetim merkezi seç.'**
  String get healthHubSheetSubtitle;

  /// No description provided for @healthQuickLog.
  ///
  /// In tr, this message translates to:
  /// **'HIZLI LOG'**
  String get healthQuickLog;

  /// No description provided for @healthAddActivity.
  ///
  /// In tr, this message translates to:
  /// **'Etkinlik ekle'**
  String get healthAddActivity;

  /// No description provided for @healthAddActivitySub.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman, yemek, ölçüm — tek formda'**
  String get healthAddActivitySub;

  /// No description provided for @healthReadyTemplates.
  ///
  /// In tr, this message translates to:
  /// **'HAZIR ŞABLONLAR'**
  String get healthReadyTemplates;

  /// No description provided for @healthWorkoutPrograms.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman programları'**
  String get healthWorkoutPrograms;

  /// No description provided for @healthWorkoutProgramsSub.
  ///
  /// In tr, this message translates to:
  /// **'StrongLifts, PPL, Couch to 5K · 8 program'**
  String get healthWorkoutProgramsSub;

  /// No description provided for @healthNutritionPlans.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme planları'**
  String get healthNutritionPlans;

  /// No description provided for @healthNutritionPlansSub.
  ///
  /// In tr, this message translates to:
  /// **'Akdeniz, Keto, IF, Cut/Bulk · 9 plan'**
  String get healthNutritionPlansSub;

  /// No description provided for @healthSupplementStacks.
  ///
  /// In tr, this message translates to:
  /// **'Supplement stack\'leri'**
  String get healthSupplementStacks;

  /// No description provided for @healthSupplementStacksSub.
  ///
  /// In tr, this message translates to:
  /// **'Sabah, akşam, pre-workout · 8 stack'**
  String get healthSupplementStacksSub;

  /// No description provided for @healthManagement.
  ///
  /// In tr, this message translates to:
  /// **'YÖNETİM'**
  String get healthManagement;

  /// No description provided for @healthTrainingManagementMenu.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman yönetimi'**
  String get healthTrainingManagementMenu;

  /// No description provided for @healthTrainingManagementMenuSub.
  ///
  /// In tr, this message translates to:
  /// **'Plan, set, ilerleme'**
  String get healthTrainingManagementMenuSub;

  /// No description provided for @healthNutritionManagementMenu.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme yönetimi'**
  String get healthNutritionManagementMenu;

  /// No description provided for @healthNutritionManagementMenuSub.
  ///
  /// In tr, this message translates to:
  /// **'Makro hedef, öğün şablon'**
  String get healthNutritionManagementMenuSub;

  /// No description provided for @healthMedsSupplementMenu.
  ///
  /// In tr, this message translates to:
  /// **'İlaç & supplement'**
  String get healthMedsSupplementMenu;

  /// No description provided for @healthMedsSupplementMenuSub.
  ///
  /// In tr, this message translates to:
  /// **'Aktif rejim'**
  String get healthMedsSupplementMenuSub;

  /// No description provided for @healthRoutinesMenu.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler'**
  String get healthRoutinesMenu;

  /// No description provided for @healthRoutinesMenuSub.
  ///
  /// In tr, this message translates to:
  /// **'Sabah/akşam protokol'**
  String get healthRoutinesMenuSub;

  /// No description provided for @healthTimelineMenu.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık zaman çizelgesi'**
  String get healthTimelineMenu;

  /// No description provided for @healthTimelineMenuSub.
  ///
  /// In tr, this message translates to:
  /// **'Olaylar, milestone'**
  String get healthTimelineMenuSub;

  /// No description provided for @healthRecoveryMenu.
  ///
  /// In tr, this message translates to:
  /// **'Toparlanma analizi'**
  String get healthRecoveryMenu;

  /// No description provided for @healthRecoveryMenuSub.
  ///
  /// In tr, this message translates to:
  /// **'HRV, uyku, stres yükü'**
  String get healthRecoveryMenuSub;

  /// No description provided for @healthStressAnalyticsMenu.
  ///
  /// In tr, this message translates to:
  /// **'Stres analitiği'**
  String get healthStressAnalyticsMenu;

  /// No description provided for @healthStressAnalyticsMenuSub.
  ///
  /// In tr, this message translates to:
  /// **'NASA-TLX, frekans'**
  String get healthStressAnalyticsMenuSub;

  /// No description provided for @healthPss10Menu.
  ///
  /// In tr, this message translates to:
  /// **'PSS-10 ölçeği'**
  String get healthPss10Menu;

  /// No description provided for @healthPss10MenuSub.
  ///
  /// In tr, this message translates to:
  /// **'10 soru · algılanan stres'**
  String get healthPss10MenuSub;

  /// No description provided for @healthIntegrationsMenu.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık entegrasyonları'**
  String get healthIntegrationsMenu;

  /// No description provided for @healthIntegrationsMenuSub.
  ///
  /// In tr, this message translates to:
  /// **'Apple Health / Watch / Fit'**
  String get healthIntegrationsMenuSub;

  /// No description provided for @healthReadinessLabel.
  ///
  /// In tr, this message translates to:
  /// **'READINESS'**
  String get healthReadinessLabel;

  /// No description provided for @healthMetricMovement.
  ///
  /// In tr, this message translates to:
  /// **'Hareket'**
  String get healthMetricMovement;

  /// No description provided for @healthErrorWithDetail.
  ///
  /// In tr, this message translates to:
  /// **'Hata: {error}'**
  String healthErrorWithDetail(Object error);

  /// No description provided for @healthBiologyVitalsHeader.
  ///
  /// In tr, this message translates to:
  /// **'BİYOLOJİ & VİTALLER'**
  String get healthBiologyVitalsHeader;

  /// No description provided for @healthVitalTrendsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Vital trendler ve panel.'**
  String get healthVitalTrendsTitle;

  /// No description provided for @healthVitalTrendsHeader.
  ///
  /// In tr, this message translates to:
  /// **'VITAL TRENDLER'**
  String get healthVitalTrendsHeader;

  /// No description provided for @healthBloodPanelHeader.
  ///
  /// In tr, this message translates to:
  /// **'KAN PANELİ'**
  String get healthBloodPanelHeader;

  /// No description provided for @healthLastBloodPanel.
  ///
  /// In tr, this message translates to:
  /// **'Son kan paneli'**
  String get healthLastBloodPanel;

  /// No description provided for @healthStatusNormal.
  ///
  /// In tr, this message translates to:
  /// **'Normal'**
  String get healthStatusNormal;

  /// No description provided for @healthNutrientPanelHeader.
  ///
  /// In tr, this message translates to:
  /// **'BESİN PANELİ'**
  String get healthNutrientPanelHeader;

  /// No description provided for @healthStatusLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get healthStatusLow;

  /// No description provided for @healthRecordsHeader.
  ///
  /// In tr, this message translates to:
  /// **'SAĞLIK KAYITLARI'**
  String get healthRecordsHeader;

  /// No description provided for @healthAllergies.
  ///
  /// In tr, this message translates to:
  /// **'Alerjiler'**
  String get healthAllergies;

  /// No description provided for @healthNotRecorded.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilmemiş'**
  String get healthNotRecorded;

  /// No description provided for @healthVitalHeartRate.
  ///
  /// In tr, this message translates to:
  /// **'Kalp atışı'**
  String get healthVitalHeartRate;

  /// No description provided for @healthVitalBloodOxygen.
  ///
  /// In tr, this message translates to:
  /// **'Kan oksijeni'**
  String get healthVitalBloodOxygen;

  /// No description provided for @healthVitalBodyTemp.
  ///
  /// In tr, this message translates to:
  /// **'Vücut ısısı'**
  String get healthVitalBodyTemp;

  /// No description provided for @healthVitalBloodGlucose.
  ///
  /// In tr, this message translates to:
  /// **'Kan şekeri'**
  String get healthVitalBloodGlucose;

  /// No description provided for @healthBodyTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · Vücut'**
  String get healthBodyTopBarLabel;

  /// No description provided for @healthBodyTrackingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Vücut takibi.'**
  String get healthBodyTrackingTitle;

  /// No description provided for @healthWeightTrend90d.
  ///
  /// In tr, this message translates to:
  /// **'KİLO TRENDİ · 90 GÜN'**
  String get healthWeightTrend90d;

  /// No description provided for @healthLast5Measurements.
  ///
  /// In tr, this message translates to:
  /// **'SON 5 ÖLÇÜM'**
  String get healthLast5Measurements;

  /// No description provided for @healthNewMeasurementButton.
  ///
  /// In tr, this message translates to:
  /// **'+ Yeni ölçüm'**
  String get healthNewMeasurementButton;

  /// No description provided for @healthFromSmartScale.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı tartıdan al'**
  String get healthFromSmartScale;

  /// No description provided for @healthNutritionTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · Beslenme'**
  String get healthNutritionTopBarLabel;

  /// No description provided for @healthDailyNutritionHeader.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLÜK BESLENME'**
  String get healthDailyNutritionHeader;

  /// No description provided for @healthTodaysBalanceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün dengesi.'**
  String get healthTodaysBalanceTitle;

  /// No description provided for @healthMealTimelineHeader.
  ///
  /// In tr, this message translates to:
  /// **'ÖĞÜN TİMELINE'**
  String get healthMealTimelineHeader;

  /// No description provided for @healthLowProteinWarning.
  ///
  /// In tr, this message translates to:
  /// **'Düşük protein alımı — bir protein shake düşünebilirsin.'**
  String get healthLowProteinWarning;

  /// No description provided for @healthMacroCalories.
  ///
  /// In tr, this message translates to:
  /// **'Kalori'**
  String get healthMacroCalories;

  /// No description provided for @healthMacroProtein.
  ///
  /// In tr, this message translates to:
  /// **'Protein'**
  String get healthMacroProtein;

  /// No description provided for @healthMacroCarbs.
  ///
  /// In tr, this message translates to:
  /// **'Karb'**
  String get healthMacroCarbs;

  /// No description provided for @healthMacroFat.
  ///
  /// In tr, this message translates to:
  /// **'Yağ'**
  String get healthMacroFat;

  /// No description provided for @healthTrainingTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · Antrenman'**
  String get healthTrainingTopBarLabel;

  /// No description provided for @healthFitnessBodyHeader.
  ///
  /// In tr, this message translates to:
  /// **'FİTNESS & VÜCUT'**
  String get healthFitnessBodyHeader;

  /// No description provided for @healthTrainingFormTitle.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman ve form.'**
  String get healthTrainingFormTitle;

  /// No description provided for @healthWeeklyProgressHeader.
  ///
  /// In tr, this message translates to:
  /// **'HAFTALIK İLERLEME'**
  String get healthWeeklyProgressHeader;

  /// No description provided for @healthSparklineSoon.
  ///
  /// In tr, this message translates to:
  /// **'Sparkline (yakında)'**
  String get healthSparklineSoon;

  /// No description provided for @healthTrainingProgramHeader.
  ///
  /// In tr, this message translates to:
  /// **'ANTRENMAN PROGRAMI'**
  String get healthTrainingProgramHeader;

  /// No description provided for @healthNoPlan.
  ///
  /// In tr, this message translates to:
  /// **'Plan yok'**
  String get healthNoPlan;

  /// No description provided for @healthActiveMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} aktif dakika'**
  String healthActiveMinutes(Object minutes);

  /// No description provided for @healthBodyCompositionHeader.
  ///
  /// In tr, this message translates to:
  /// **'VÜCUT KOMPOZİSYONU'**
  String get healthBodyCompositionHeader;

  /// No description provided for @healthNoDataYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz veri yok.'**
  String get healthNoDataYet;

  /// No description provided for @healthStatWeight.
  ///
  /// In tr, this message translates to:
  /// **'Ağırlık'**
  String get healthStatWeight;

  /// No description provided for @healthStatFat.
  ///
  /// In tr, this message translates to:
  /// **'Yağ'**
  String get healthStatFat;

  /// No description provided for @healthStatMuscle.
  ///
  /// In tr, this message translates to:
  /// **'Kas'**
  String get healthStatMuscle;

  /// No description provided for @healthWellnessTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · Wellness Skoru'**
  String get healthWellnessTopBarLabel;

  /// No description provided for @healthWellnessScoreTitle.
  ///
  /// In tr, this message translates to:
  /// **'Wellness Skoru'**
  String get healthWellnessScoreTitle;

  /// No description provided for @healthDailyReadinessSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hazır olma durumu'**
  String get healthDailyReadinessSubtitle;

  /// No description provided for @healthTotalWellness.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Wellness'**
  String get healthTotalWellness;

  /// No description provided for @healthLowConfidenceWarning.
  ///
  /// In tr, this message translates to:
  /// **'Düşük güven ({percent}%). Bazı veriler eksik (Uyku, HRV veya Aktivite).'**
  String healthLowConfidenceWarning(Object percent);

  /// No description provided for @healthDomainDistribution.
  ///
  /// In tr, this message translates to:
  /// **'ALAN DAĞILIMI'**
  String get healthDomainDistribution;

  /// No description provided for @healthFactors.
  ///
  /// In tr, this message translates to:
  /// **'Faktörler'**
  String get healthFactors;

  /// No description provided for @healthSuggestion.
  ///
  /// In tr, this message translates to:
  /// **'Öneri'**
  String get healthSuggestion;

  /// No description provided for @healthMedicalDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi amaçlıdır; tıbbi tavsiye değildir.'**
  String get healthMedicalDisclaimer;

  /// No description provided for @healthMedTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · İlaç'**
  String get healthMedTopBarLabel;

  /// No description provided for @healthMedSupplementHeader.
  ///
  /// In tr, this message translates to:
  /// **'İLAÇ & SUPPLEMENT'**
  String get healthMedSupplementHeader;

  /// No description provided for @healthTodaysScheduleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün programı.'**
  String get healthTodaysScheduleTitle;

  /// No description provided for @healthTodaysScheduleHeader.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNÜN PROGRAMI'**
  String get healthTodaysScheduleHeader;

  /// No description provided for @healthNoMedsToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için ilaç planlı değil.'**
  String get healthNoMedsToday;

  /// No description provided for @healthInteractionWarning.
  ///
  /// In tr, this message translates to:
  /// **'Etkileşim uyarısı'**
  String get healthInteractionWarning;

  /// No description provided for @healthInteractionWarningBody.
  ///
  /// In tr, this message translates to:
  /// **'Magnezyum ve antibiyotikler 2 saat içinde alınırsa etkileşim olası.'**
  String get healthInteractionWarningBody;

  /// No description provided for @healthSupplementStackHeader.
  ///
  /// In tr, this message translates to:
  /// **'SUPPLEMENT STACK'**
  String get healthSupplementStackHeader;

  /// No description provided for @healthMedSaveFailedSnack.
  ///
  /// In tr, this message translates to:
  /// **'İlaç kaydedilemedi: {error}'**
  String healthMedSaveFailedSnack(Object error);

  /// No description provided for @healthVitalsTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · Vitals'**
  String get healthVitalsTopBarLabel;

  /// No description provided for @healthVitalSignalsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaşamsal sinyaller.'**
  String get healthVitalSignalsTitle;

  /// No description provided for @healthBloodworkTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · Biyoloji · Kan tahlili'**
  String get healthBloodworkTopBarLabel;

  /// No description provided for @healthLastBloodworkMeta.
  ///
  /// In tr, this message translates to:
  /// **'SON TAHLİL · 14 ŞUBAT · PANEL 3'**
  String get healthLastBloodworkMeta;

  /// No description provided for @healthAllMarkersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm marker\'lar.'**
  String get healthAllMarkersTitle;

  /// No description provided for @healthMarkersOutOfRangeMeta.
  ///
  /// In tr, this message translates to:
  /// **'{count} MARKER · 3 SINIR DIŞI'**
  String healthMarkersOutOfRangeMeta(Object count);

  /// No description provided for @healthAddPanelButton.
  ///
  /// In tr, this message translates to:
  /// **'+ Panel ekle'**
  String get healthAddPanelButton;

  /// No description provided for @healthDownloadPdf.
  ///
  /// In tr, this message translates to:
  /// **'PDF olarak indir'**
  String get healthDownloadPdf;

  /// No description provided for @healthShareWithDoctor.
  ///
  /// In tr, this message translates to:
  /// **'Doktora paylaş'**
  String get healthShareWithDoctor;

  /// No description provided for @healthBloodworkFooterHelp.
  ///
  /// In tr, this message translates to:
  /// **'Panel PDF\'lerini sürükle bırak ya da fotoğraf çek — AI marker\'ları otomatik çıkarır. Referans aralıkları laboratuvara göre normalize edilir.'**
  String get healthBloodworkFooterHelp;

  /// No description provided for @healthBloodworkEntryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kayıt'**
  String get healthBloodworkEntryTitle;

  /// No description provided for @healthMarkerLabel.
  ///
  /// In tr, this message translates to:
  /// **'Marker'**
  String get healthMarkerLabel;

  /// No description provided for @healthNoteOptionalHint.
  ///
  /// In tr, this message translates to:
  /// **'Not (opsiyonel)'**
  String get healthNoteOptionalHint;

  /// No description provided for @healthMarkerSavedSnack.
  ///
  /// In tr, this message translates to:
  /// **'{marker} kaydedildi'**
  String healthMarkerSavedSnack(Object marker);

  /// No description provided for @healthMarkerSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Marker ara…'**
  String get healthMarkerSearchHint;

  /// No description provided for @healthStatusOutOfOptimal.
  ///
  /// In tr, this message translates to:
  /// **'Optimal dışı'**
  String get healthStatusOutOfOptimal;

  /// No description provided for @healthMarkerNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Marker bulunamadı'**
  String get healthMarkerNotFound;

  /// No description provided for @healthEnterNewValue.
  ///
  /// In tr, this message translates to:
  /// **'Yeni değer gir'**
  String get healthEnterNewValue;

  /// No description provided for @healthReferenceRange.
  ///
  /// In tr, this message translates to:
  /// **'Referans aralığı'**
  String get healthReferenceRange;

  /// No description provided for @healthStatusOptimal.
  ///
  /// In tr, this message translates to:
  /// **'Optimal'**
  String get healthStatusOptimal;

  /// No description provided for @healthStatusBorderlineLong.
  ///
  /// In tr, this message translates to:
  /// **'Sınırda'**
  String get healthStatusBorderlineLong;

  /// No description provided for @healthStatusHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get healthStatusHigh;

  /// No description provided for @healthWhenLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük olduğunda'**
  String get healthWhenLow;

  /// No description provided for @healthWhenHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek olduğunda'**
  String get healthWhenHigh;

  /// No description provided for @healthTrainingManagementTitle.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman Yönetimi'**
  String get healthTrainingManagementTitle;

  /// No description provided for @healthAddProgram.
  ///
  /// In tr, this message translates to:
  /// **'Program ekle'**
  String get healthAddProgram;

  /// No description provided for @healthMedsManagementTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlaç & Supplement'**
  String get healthMedsManagementTitle;

  /// No description provided for @healthNutritionLabTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme Laboratuvarı'**
  String get healthNutritionLabTitle;

  /// No description provided for @healthRoutinesManagementTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük & Haftalık Rutinler'**
  String get healthRoutinesManagementTitle;

  /// No description provided for @healthPss10ScreenTitle.
  ///
  /// In tr, this message translates to:
  /// **'PSS-10 Değerlendirmesi'**
  String get healthPss10ScreenTitle;

  /// No description provided for @healthTimelineScreenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık Zaman Çizelgesi'**
  String get healthTimelineScreenTitle;

  /// No description provided for @healthConnectScreenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık Entegrasyonları'**
  String get healthConnectScreenTitle;

  /// No description provided for @healthAnalyticsScreenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık Analitiği'**
  String get healthAnalyticsScreenTitle;

  /// No description provided for @homeTopBarAreas.
  ///
  /// In tr, this message translates to:
  /// **'5 alan · {date}'**
  String homeTopBarAreas(Object date);

  /// No description provided for @homeDomainHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get homeDomainHealth;

  /// No description provided for @homeDomainFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get homeDomainFinance;

  /// No description provided for @homeDomainEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get homeDomainEducation;

  /// No description provided for @homeDomainLife.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam'**
  String get homeDomainLife;

  /// No description provided for @homeDomainVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get homeDomainVehicle;

  /// No description provided for @homeVehicleWithName.
  ///
  /// In tr, this message translates to:
  /// **'Araç · {name}'**
  String homeVehicleWithName(Object name);

  /// No description provided for @homeVehicleNoneAdded.
  ///
  /// In tr, this message translates to:
  /// **'araç eklenmedi'**
  String get homeVehicleNoneAdded;

  /// No description provided for @homeVehicleService.
  ///
  /// In tr, this message translates to:
  /// **'servis {date}'**
  String homeVehicleService(Object date);

  /// No description provided for @homeMetricSleep.
  ///
  /// In tr, this message translates to:
  /// **'{hours}s uyku'**
  String homeMetricSleep(Object hours);

  /// No description provided for @homeMetricStreak.
  ///
  /// In tr, this message translates to:
  /// **'Seri {days} gün'**
  String homeMetricStreak(Object days);

  /// No description provided for @homeMetricMinutesToday.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk bugün'**
  String homeMetricMinutesToday(Object minutes);

  /// No description provided for @homeMetricTasks.
  ///
  /// In tr, this message translates to:
  /// **'{completed}/{total} görev'**
  String homeMetricTasks(Object completed, Object total);

  /// No description provided for @homeMetricAlignment.
  ///
  /// In tr, this message translates to:
  /// **'Hizalama {score}/10'**
  String homeMetricAlignment(Object score);

  /// No description provided for @homeMetricHabits.
  ///
  /// In tr, this message translates to:
  /// **'{count} alışkanlık'**
  String homeMetricHabits(Object count);

  /// No description provided for @lifeTopBarHome.
  ///
  /// In tr, this message translates to:
  /// **'Alanlar · Yaşam'**
  String get lifeTopBarHome;

  /// No description provided for @lifeTopBarHabits.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Alışkanlıklar'**
  String get lifeTopBarHabits;

  /// No description provided for @lifeTopBarQuarterlyPlan.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Çeyreklik Plan'**
  String get lifeTopBarQuarterlyPlan;

  /// No description provided for @lifeTopBarGoals.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Hedefler'**
  String get lifeTopBarGoals;

  /// No description provided for @lifeTopBarCharacter.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Karakter'**
  String get lifeTopBarCharacter;

  /// No description provided for @lifeTopBarMeditation.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Meditasyon'**
  String get lifeTopBarMeditation;

  /// No description provided for @lifeTopBarBreathing.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Nefes'**
  String get lifeTopBarBreathing;

  /// No description provided for @lifeTopBarVision.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Vizyon'**
  String get lifeTopBarVision;

  /// No description provided for @lifeTopBarLifestyle.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Yaşam Tarzı'**
  String get lifeTopBarLifestyle;

  /// No description provided for @lifeTopBarFreedom.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Özgürlük simülatörü'**
  String get lifeTopBarFreedom;

  /// No description provided for @lifeTopBarGratitude.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Şükran'**
  String get lifeTopBarGratitude;

  /// No description provided for @lifeCenterScreenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam Merkezi'**
  String get lifeCenterScreenTitle;

  /// No description provided for @lifePillToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get lifePillToday;

  /// No description provided for @lifePillGoals.
  ///
  /// In tr, this message translates to:
  /// **'Hedefler'**
  String get lifePillGoals;

  /// No description provided for @lifePillAlignment.
  ///
  /// In tr, this message translates to:
  /// **'Hizalama'**
  String get lifePillAlignment;

  /// No description provided for @lifePillCharacter.
  ///
  /// In tr, this message translates to:
  /// **'Karakter'**
  String get lifePillCharacter;

  /// No description provided for @lifePillVision.
  ///
  /// In tr, this message translates to:
  /// **'Vizyon'**
  String get lifePillVision;

  /// No description provided for @lifeRoleTagPsychologist.
  ///
  /// In tr, this message translates to:
  /// **'PSİKOLOG'**
  String get lifeRoleTagPsychologist;

  /// No description provided for @lifeAddLife.
  ///
  /// In tr, this message translates to:
  /// **'+ Yaşam ekle'**
  String get lifeAddLife;

  /// No description provided for @lifeHeroAlignmentThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'BU AY HİZALAMA'**
  String get lifeHeroAlignmentThisMonth;

  /// No description provided for @lifeTodayAlignmentQuestion.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜN DEĞERLERİNLE NE KADAR HİZALIYDIN?'**
  String get lifeTodayAlignmentQuestion;

  /// No description provided for @lifeTodayHabits.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNKÜ ALIŞKANLIKLAR'**
  String get lifeTodayHabits;

  /// No description provided for @lifeTodayJournal.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNKÜ JOURNAL'**
  String get lifeTodayJournal;

  /// No description provided for @lifeHabitsLoading.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlıklar yükleniyor…'**
  String get lifeHabitsLoading;

  /// No description provided for @lifeNoHabitsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz alışkanlık yok.'**
  String get lifeNoHabitsYet;

  /// No description provided for @lifeAddHabit.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlık ekle'**
  String get lifeAddHabit;

  /// No description provided for @lifeGoalsLoading.
  ///
  /// In tr, this message translates to:
  /// **'Hedefler yükleniyor…'**
  String get lifeGoalsLoading;

  /// No description provided for @lifeNoActiveQuarterlyPlan.
  ///
  /// In tr, this message translates to:
  /// **'Aktif çeyreklik plan yok.'**
  String get lifeNoActiveQuarterlyPlan;

  /// No description provided for @lifeCreateQuarterlyPlanCta.
  ///
  /// In tr, this message translates to:
  /// **'Çeyreklik plan oluştur'**
  String get lifeCreateQuarterlyPlanCta;

  /// No description provided for @lifeGoalTotal.
  ///
  /// In tr, this message translates to:
  /// **'TOPLAM'**
  String get lifeGoalTotal;

  /// No description provided for @lifeThisQuarter.
  ///
  /// In tr, this message translates to:
  /// **'Bu çeyrek'**
  String get lifeThisQuarter;

  /// No description provided for @lifeMonthlyAlignmentTrend.
  ///
  /// In tr, this message translates to:
  /// **'AYLIK HİZALAMA TRENDİ'**
  String get lifeMonthlyAlignmentTrend;

  /// No description provided for @lifeTrendThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get lifeTrendThisWeek;

  /// No description provided for @lifeTrendAverage.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama'**
  String get lifeTrendAverage;

  /// No description provided for @lifeTrendLastWeek.
  ///
  /// In tr, this message translates to:
  /// **'Geçen hafta'**
  String get lifeTrendLastWeek;

  /// No description provided for @lifeTrendTwoWeeksAgo.
  ///
  /// In tr, this message translates to:
  /// **'2 hafta önce'**
  String get lifeTrendTwoWeeksAgo;

  /// No description provided for @lifeTrendThreeWeeksAgo.
  ///
  /// In tr, this message translates to:
  /// **'3 hafta önce'**
  String get lifeTrendThreeWeeksAgo;

  /// No description provided for @lifeTrendMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get lifeTrendMonthly;

  /// No description provided for @lifeTrendRising.
  ///
  /// In tr, this message translates to:
  /// **'yükseliş'**
  String get lifeTrendRising;

  /// No description provided for @lifeTrendFalling.
  ///
  /// In tr, this message translates to:
  /// **'düşüş'**
  String get lifeTrendFalling;

  /// No description provided for @lifeTrendNotEnoughData.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yeterli veri yok'**
  String get lifeTrendNotEnoughData;

  /// No description provided for @lifeCharacterEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Karakter özellikleri, günlük ve alışkanlık verilerin yeterli hâle geldiğinde burada görünür.'**
  String get lifeCharacterEmptyMessage;

  /// No description provided for @lifeOpenCharacterFarm.
  ///
  /// In tr, this message translates to:
  /// **'Karakter çiftliğini aç'**
  String get lifeOpenCharacterFarm;

  /// No description provided for @lifeVisionEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Henüz 10 yıllık vizyonunu yazmadın. Hayatının her alanı için nasıl bir gelecek istediğini buraya yaz.'**
  String get lifeVisionEmptyMessage;

  /// No description provided for @lifeOpenVisionNotebook.
  ///
  /// In tr, this message translates to:
  /// **'Vizyon defterini aç'**
  String get lifeOpenVisionNotebook;

  /// No description provided for @lifeJournalHint.
  ///
  /// In tr, this message translates to:
  /// **'Bugün aklından neler geçiyor?'**
  String get lifeJournalHint;

  /// No description provided for @lifeSaveArrow.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet →'**
  String get lifeSaveArrow;

  /// No description provided for @lifeJournalDefaultTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get lifeJournalDefaultTitle;

  /// No description provided for @lifeJournalSaved.
  ///
  /// In tr, this message translates to:
  /// **'Günlük kaydedildi'**
  String get lifeJournalSaved;

  /// No description provided for @lifeHubTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Ekle'**
  String get lifeHubTitle;

  /// No description provided for @lifeHubSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hedef, şablon, araç — tümü tek menüde.'**
  String get lifeHubSubtitle;

  /// No description provided for @lifeHubSectionGoalMgmt.
  ///
  /// In tr, this message translates to:
  /// **'HEDEF & YÖNETİM'**
  String get lifeHubSectionGoalMgmt;

  /// No description provided for @lifeHubNewGoal.
  ///
  /// In tr, this message translates to:
  /// **'Yeni hedef'**
  String get lifeHubNewGoal;

  /// No description provided for @lifeHubNewGoalSub.
  ///
  /// In tr, this message translates to:
  /// **'SMART hedef oluştur'**
  String get lifeHubNewGoalSub;

  /// No description provided for @lifeHubQuarterlyPlan.
  ///
  /// In tr, this message translates to:
  /// **'Çeyreklik plan'**
  String get lifeHubQuarterlyPlan;

  /// No description provided for @lifeHubQuarterlyPlanSub.
  ///
  /// In tr, this message translates to:
  /// **'12 hafta · vizyon → görev'**
  String get lifeHubQuarterlyPlanSub;

  /// No description provided for @lifeHubHabits.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlıklar'**
  String get lifeHubHabits;

  /// No description provided for @lifeHubHabitsSub.
  ///
  /// In tr, this message translates to:
  /// **'Takip + ilerleme'**
  String get lifeHubHabitsSub;

  /// No description provided for @lifeHubSectionTemplates.
  ///
  /// In tr, this message translates to:
  /// **'YAŞAM ŞABLONLARI'**
  String get lifeHubSectionTemplates;

  /// No description provided for @lifeHubHabitFrameworks.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlık çerçeveleri'**
  String get lifeHubHabitFrameworks;

  /// No description provided for @lifeHubMeditationPrograms.
  ///
  /// In tr, this message translates to:
  /// **'Meditasyon programları'**
  String get lifeHubMeditationPrograms;

  /// No description provided for @lifeHubBreathingExercises.
  ///
  /// In tr, this message translates to:
  /// **'Nefes egzersizleri'**
  String get lifeHubBreathingExercises;

  /// No description provided for @lifeHubGratitudeJournalTemplate.
  ///
  /// In tr, this message translates to:
  /// **'Şükran & journal'**
  String get lifeHubGratitudeJournalTemplate;

  /// No description provided for @lifeHubGoalFrameworks.
  ///
  /// In tr, this message translates to:
  /// **'Hedef çerçeveleri'**
  String get lifeHubGoalFrameworks;

  /// No description provided for @lifeHubSectionTools.
  ///
  /// In tr, this message translates to:
  /// **'YAŞAM ARAÇLARI'**
  String get lifeHubSectionTools;

  /// No description provided for @lifeHubProjects.
  ///
  /// In tr, this message translates to:
  /// **'Projeler'**
  String get lifeHubProjects;

  /// No description provided for @lifeHubProjectsSub.
  ///
  /// In tr, this message translates to:
  /// **'Aktif çeyrek projeler'**
  String get lifeHubProjectsSub;

  /// No description provided for @lifeHubCharacterFarm.
  ///
  /// In tr, this message translates to:
  /// **'Karakter çiftliği'**
  String get lifeHubCharacterFarm;

  /// No description provided for @lifeHubCharacterFarmSub.
  ///
  /// In tr, this message translates to:
  /// **'6 özellik · uzun-vade alışkanlık'**
  String get lifeHubCharacterFarmSub;

  /// No description provided for @lifeHubVisionNotebook.
  ///
  /// In tr, this message translates to:
  /// **'Vizyon defteri'**
  String get lifeHubVisionNotebook;

  /// No description provided for @lifeHubVisionNotebookSub.
  ///
  /// In tr, this message translates to:
  /// **'1/3/5/10 yıl hayalleri'**
  String get lifeHubVisionNotebookSub;

  /// No description provided for @lifeHubFreedomSimulator.
  ///
  /// In tr, this message translates to:
  /// **'Özgürlük simülatörü'**
  String get lifeHubFreedomSimulator;

  /// No description provided for @lifeHubFreedomSimulatorSub.
  ///
  /// In tr, this message translates to:
  /// **'Pasif gelir vs gider runway'**
  String get lifeHubFreedomSimulatorSub;

  /// No description provided for @lifeHubLifeJournal.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam günlüğü'**
  String get lifeHubLifeJournal;

  /// No description provided for @lifeHubLifeJournalSub.
  ///
  /// In tr, this message translates to:
  /// **'Anlık his + günlük yansıma'**
  String get lifeHubLifeJournalSub;

  /// No description provided for @lifeHubBreathingSub.
  ///
  /// In tr, this message translates to:
  /// **'Pratik ekranı'**
  String get lifeHubBreathingSub;

  /// No description provided for @lifeHubGratitudeJournal.
  ///
  /// In tr, this message translates to:
  /// **'Şükran günlüğü'**
  String get lifeHubGratitudeJournal;

  /// No description provided for @lifeHubGratitudeJournalSub.
  ///
  /// In tr, this message translates to:
  /// **'3 madde · akşam ritüeli'**
  String get lifeHubGratitudeJournalSub;

  /// No description provided for @lifeHubMeditationProgramsSub.
  ///
  /// In tr, this message translates to:
  /// **'6 program · 7-30 gün'**
  String get lifeHubMeditationProgramsSub;

  /// No description provided for @lifeHabitsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlıklar'**
  String get lifeHabitsTitle;

  /// No description provided for @lifeHabitsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz alışkanlık eklenmedi'**
  String get lifeHabitsEmptyTitle;

  /// No description provided for @lifeHabitsEmptyHint.
  ///
  /// In tr, this message translates to:
  /// **'Aşağıdaki + butonuna dokunarak başlayabilirsin'**
  String get lifeHabitsEmptyHint;

  /// No description provided for @lifeHabitsAllDone.
  ///
  /// In tr, this message translates to:
  /// **'Harika! Tüm alışkanlıklar tamam!'**
  String get lifeHabitsAllDone;

  /// No description provided for @lifeHabitsKeepGoing.
  ///
  /// In tr, this message translates to:
  /// **'Devam et, yaklaşıyorsun!'**
  String get lifeHabitsKeepGoing;

  /// No description provided for @lifeHabitChained.
  ///
  /// In tr, this message translates to:
  /// **'Zincirli'**
  String get lifeHabitChained;

  /// No description provided for @lifeNewHabit.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Alışkanlık'**
  String get lifeNewHabit;

  /// No description provided for @lifeHabitNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlık adı...'**
  String get lifeHabitNameHint;

  /// No description provided for @lifeChooseIcon.
  ///
  /// In tr, this message translates to:
  /// **'İkon seç'**
  String get lifeChooseIcon;

  /// No description provided for @lifeFrequency.
  ///
  /// In tr, this message translates to:
  /// **'Sıklık'**
  String get lifeFrequency;

  /// No description provided for @lifeFreqDaily.
  ///
  /// In tr, this message translates to:
  /// **'Her gün'**
  String get lifeFreqDaily;

  /// No description provided for @lifeFreqWeekdays.
  ///
  /// In tr, this message translates to:
  /// **'Hafta içi'**
  String get lifeFreqWeekdays;

  /// No description provided for @lifeFreqWeekends.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu'**
  String get lifeFreqWeekends;

  /// No description provided for @lifeFreqCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel'**
  String get lifeFreqCustom;

  /// No description provided for @lifeAddHabitButton.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlık Ekle'**
  String get lifeAddHabitButton;

  /// No description provided for @lifeQpEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktif çeyreklik plan yok'**
  String get lifeQpEmptyTitle;

  /// No description provided for @lifeQpEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'12 haftalık bir plan oluşturup\nenerjini önemli olana yönlendir.'**
  String get lifeQpEmptyBody;

  /// No description provided for @lifeQpCreateButton.
  ///
  /// In tr, this message translates to:
  /// **'Çeyreklik Plan Oluştur'**
  String get lifeQpCreateButton;

  /// No description provided for @lifeQpNotStarted.
  ///
  /// In tr, this message translates to:
  /// **'Plan henüz başlamadı'**
  String get lifeQpNotStarted;

  /// No description provided for @lifeQpCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Plan tamamlandı'**
  String get lifeQpCompleted;

  /// No description provided for @lifeQpVision.
  ///
  /// In tr, this message translates to:
  /// **'Vizyon'**
  String get lifeQpVision;

  /// No description provided for @lifeQpVisionPlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'Çeyreklik vizyonunu yazmak için dokun...'**
  String get lifeQpVisionPlaceholder;

  /// No description provided for @lifeQpAddFirstGoal.
  ///
  /// In tr, this message translates to:
  /// **'İlk hedefini eklemek için + butonuna dokun (en fazla 4)'**
  String get lifeQpAddFirstGoal;

  /// No description provided for @lifeQpTimelineTitle.
  ///
  /// In tr, this message translates to:
  /// **'12 Hafta Zaman Çizelgesi'**
  String get lifeQpTimelineTitle;

  /// No description provided for @lifeQpVisionStatementTitle.
  ///
  /// In tr, this message translates to:
  /// **'Vizyon İfadesi'**
  String get lifeQpVisionStatementTitle;

  /// No description provided for @lifeQpVisionHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu çeyreğin neyle ilgili olmasını istiyorsun?'**
  String get lifeQpVisionHint;

  /// No description provided for @lifeSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get lifeSave;

  /// No description provided for @lifeNewGoalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Hedef'**
  String get lifeNewGoalTitle;

  /// No description provided for @lifeEditGoalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hedefi Düzenle'**
  String get lifeEditGoalTitle;

  /// No description provided for @lifeGoalName.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Adı'**
  String get lifeGoalName;

  /// No description provided for @lifeDescriptionOptional.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (opsiyonel)'**
  String get lifeDescriptionOptional;

  /// No description provided for @lifeModule.
  ///
  /// In tr, this message translates to:
  /// **'Modül'**
  String get lifeModule;

  /// No description provided for @lifeTargetValue.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Değer'**
  String get lifeTargetValue;

  /// No description provided for @lifeUnit.
  ///
  /// In tr, this message translates to:
  /// **'Birim'**
  String get lifeUnit;

  /// No description provided for @lifeCurrentValue.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut Değer'**
  String get lifeCurrentValue;

  /// No description provided for @lifePriorityRange.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik (1-4)'**
  String get lifePriorityRange;

  /// No description provided for @lifeAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get lifeAdd;

  /// No description provided for @lifeUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle'**
  String get lifeUpdate;

  /// No description provided for @lifeModuleHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get lifeModuleHealth;

  /// No description provided for @lifeModuleEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get lifeModuleEducation;

  /// No description provided for @lifeModuleFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get lifeModuleFinance;

  /// No description provided for @lifeModuleLife.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam'**
  String get lifeModuleLife;

  /// No description provided for @lifeDeleteGoalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hedefi Sil'**
  String get lifeDeleteGoalTitle;

  /// No description provided for @lifeCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get lifeCancel;

  /// No description provided for @lifeDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get lifeDelete;

  /// No description provided for @lifeDeletePlanTitle.
  ///
  /// In tr, this message translates to:
  /// **'Planı Sil'**
  String get lifeDeletePlanTitle;

  /// No description provided for @lifeDeletePlanConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu çeyreklik planı silmek istediğinden emin misin?'**
  String get lifeDeletePlanConfirm;

  /// No description provided for @lifeCenterDailyAlignment.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLÜK UYUM'**
  String get lifeCenterDailyAlignment;

  /// No description provided for @lifeCenterScoreEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get lifeCenterScoreEducation;

  /// No description provided for @lifeCenterScoreHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get lifeCenterScoreHealth;

  /// No description provided for @lifeCenterScoreFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get lifeCenterScoreFinance;

  /// No description provided for @lifeCenterScoreLifeCenter.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam Merkezi'**
  String get lifeCenterScoreLifeCenter;

  /// No description provided for @lifeCenterScoreSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get lifeCenterScoreSleep;

  /// No description provided for @lifeCenterLongTermQuestion.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜN UZUN VADELİ HEDEFLERİN İÇİN NE YAPTIN?'**
  String get lifeCenterLongTermQuestion;

  /// No description provided for @lifeCenterEntryHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. 2 saat sınav çalıştım, 3 iş başvurusu gönderdim...'**
  String get lifeCenterEntryHint;

  /// No description provided for @lifeCenterCategory.
  ///
  /// In tr, this message translates to:
  /// **'KATEGORİ'**
  String get lifeCenterCategory;

  /// No description provided for @lifeCenterAddEntry.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ekle'**
  String get lifeCenterAddEntry;

  /// No description provided for @lifeCenterNoEntries.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıt yok. İlerlemeni yansıt.'**
  String get lifeCenterNoEntries;

  /// No description provided for @lifeCenterEmptyEntryWarning.
  ///
  /// In tr, this message translates to:
  /// **'İlerlemen hakkında bir şey yaz'**
  String get lifeCenterEmptyEntryWarning;

  /// No description provided for @lifeGoalCreateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Oluştur'**
  String get lifeGoalCreateTitle;

  /// No description provided for @lifeGoalCreateSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'SMART hedef tanımla'**
  String get lifeGoalCreateSubtitle;

  /// No description provided for @lifeGoalInfoSection.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Bilgileri'**
  String get lifeGoalInfoSection;

  /// No description provided for @lifeGoalFieldTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get lifeGoalFieldTitle;

  /// No description provided for @lifeGoalTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'Hedefinin adı'**
  String get lifeGoalTitleHint;

  /// No description provided for @lifeGoalFieldDescription.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get lifeGoalFieldDescription;

  /// No description provided for @lifeGoalDescriptionHint.
  ///
  /// In tr, this message translates to:
  /// **'Hedefini detaylı açıkla'**
  String get lifeGoalDescriptionHint;

  /// No description provided for @lifeGoalCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get lifeGoalCategory;

  /// No description provided for @lifeGoalCatHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get lifeGoalCatHealth;

  /// No description provided for @lifeGoalCatFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get lifeGoalCatFinance;

  /// No description provided for @lifeGoalCatEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get lifeGoalCatEducation;

  /// No description provided for @lifeGoalCatCareer.
  ///
  /// In tr, this message translates to:
  /// **'Kariyer'**
  String get lifeGoalCatCareer;

  /// No description provided for @lifeGoalCatRelationships.
  ///
  /// In tr, this message translates to:
  /// **'İlişkiler'**
  String get lifeGoalCatRelationships;

  /// No description provided for @lifeGoalCatPersonalGrowth.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel Gelişim'**
  String get lifeGoalCatPersonalGrowth;

  /// No description provided for @lifeGoalTermType.
  ///
  /// In tr, this message translates to:
  /// **'Vade Tipi'**
  String get lifeGoalTermType;

  /// No description provided for @lifeGoalTermShort.
  ///
  /// In tr, this message translates to:
  /// **'Kısa Vadeli'**
  String get lifeGoalTermShort;

  /// No description provided for @lifeGoalTermShortRange.
  ///
  /// In tr, this message translates to:
  /// **'1-3 ay'**
  String get lifeGoalTermShortRange;

  /// No description provided for @lifeGoalTermMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta Vadeli'**
  String get lifeGoalTermMedium;

  /// No description provided for @lifeGoalTermMediumRange.
  ///
  /// In tr, this message translates to:
  /// **'3-12 ay'**
  String get lifeGoalTermMediumRange;

  /// No description provided for @lifeGoalTermLong.
  ///
  /// In tr, this message translates to:
  /// **'Uzun Vadeli'**
  String get lifeGoalTermLong;

  /// No description provided for @lifeGoalTermLongRange.
  ///
  /// In tr, this message translates to:
  /// **'1-5 yıl'**
  String get lifeGoalTermLongRange;

  /// No description provided for @lifeGoalMeasurable.
  ///
  /// In tr, this message translates to:
  /// **'Ölçülebilir Hedef'**
  String get lifeGoalMeasurable;

  /// No description provided for @lifeGoalTargetValue.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Değer'**
  String get lifeGoalTargetValue;

  /// No description provided for @lifeGoalUnit.
  ///
  /// In tr, this message translates to:
  /// **'Birim'**
  String get lifeGoalUnit;

  /// No description provided for @lifeGoalUnitHint.
  ///
  /// In tr, this message translates to:
  /// **'km, TL, kitap...'**
  String get lifeGoalUnitHint;

  /// No description provided for @lifeGoalDeadline.
  ///
  /// In tr, this message translates to:
  /// **'Son Tarih'**
  String get lifeGoalDeadline;

  /// No description provided for @lifeGoalPickDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç...'**
  String get lifeGoalPickDate;

  /// No description provided for @lifeGoalMilestones.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre Taşları'**
  String get lifeGoalMilestones;

  /// No description provided for @lifeGoalAddMilestone.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre Taşı Ekle'**
  String get lifeGoalAddMilestone;

  /// No description provided for @lifeGoalPriority.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik'**
  String get lifeGoalPriority;

  /// No description provided for @lifeGoalPriorityLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get lifeGoalPriorityLow;

  /// No description provided for @lifeGoalPriorityMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get lifeGoalPriorityMedium;

  /// No description provided for @lifeGoalPriorityHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get lifeGoalPriorityHigh;

  /// No description provided for @lifeGoalPriorityCritical.
  ///
  /// In tr, this message translates to:
  /// **'Kritik'**
  String get lifeGoalPriorityCritical;

  /// No description provided for @lifeGoalCreateButton.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Oluştur'**
  String get lifeGoalCreateButton;

  /// No description provided for @lifeGoalActiveGoals.
  ///
  /// In tr, this message translates to:
  /// **'Aktif Hedefler'**
  String get lifeGoalActiveGoals;

  /// No description provided for @lifeMilestoneDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre Taşı'**
  String get lifeMilestoneDialogTitle;

  /// No description provided for @lifeMilestoneNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Alt hedef adı'**
  String get lifeMilestoneNameHint;

  /// No description provided for @lifeMilestoneDateOptional.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç (opsiyonel)'**
  String get lifeMilestoneDateOptional;

  /// No description provided for @lifeGoalEmptyTitleWarning.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen bir hedef başlığı girin'**
  String get lifeGoalEmptyTitleWarning;

  /// No description provided for @lifeGoalCreated.
  ///
  /// In tr, this message translates to:
  /// **'Hedef oluşturuldu'**
  String get lifeGoalCreated;

  /// No description provided for @lifeLifestyleHubTitle.
  ///
  /// In tr, this message translates to:
  /// **'Lifestyle Hub'**
  String get lifeLifestyleHubTitle;

  /// No description provided for @lifeLifestyleTabWatch.
  ///
  /// In tr, this message translates to:
  /// **'İzleme'**
  String get lifeLifestyleTabWatch;

  /// No description provided for @lifeLifestyleTabLibrary.
  ///
  /// In tr, this message translates to:
  /// **'Kütüphane'**
  String get lifeLifestyleTabLibrary;

  /// No description provided for @lifeLifestyleTabPlay.
  ///
  /// In tr, this message translates to:
  /// **'Oyun'**
  String get lifeLifestyleTabPlay;

  /// No description provided for @lifeLifestyleAddComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Yakında: Aktivite ekleme'**
  String get lifeLifestyleAddComingSoon;

  /// No description provided for @lifeLifestyleEmptyWatch.
  ///
  /// In tr, this message translates to:
  /// **'Henüz film veya dizi yok'**
  String get lifeLifestyleEmptyWatch;

  /// No description provided for @lifeLifestyleEmptyRead.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kitap yok'**
  String get lifeLifestyleEmptyRead;

  /// No description provided for @lifeLifestyleEmptyPlay.
  ///
  /// In tr, this message translates to:
  /// **'Henüz oyun veya hobi yok'**
  String get lifeLifestyleEmptyPlay;

  /// No description provided for @lifeMeditationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Meditasyon Programları'**
  String get lifeMeditationTitle;

  /// No description provided for @lifeMeditationSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıçtan ileri seviyeye rehberli pratikler'**
  String get lifeMeditationSubtitle;

  /// No description provided for @lifeMeditationSessions.
  ///
  /// In tr, this message translates to:
  /// **'OTURUMLAR'**
  String get lifeMeditationSessions;

  /// No description provided for @lifeMeditationStart.
  ///
  /// In tr, this message translates to:
  /// **'PROGRAMI BAŞLAT'**
  String get lifeMeditationStart;

  /// No description provided for @lifeBreathingTitle.
  ///
  /// In tr, this message translates to:
  /// **'4 dakika nefes.'**
  String get lifeBreathingTitle;

  /// No description provided for @lifeBreathingPhaseInhale.
  ///
  /// In tr, this message translates to:
  /// **'nefes al'**
  String get lifeBreathingPhaseInhale;

  /// No description provided for @lifeBreathingPhaseHold.
  ///
  /// In tr, this message translates to:
  /// **'tut'**
  String get lifeBreathingPhaseHold;

  /// No description provided for @lifeBreathingPhaseExhale.
  ///
  /// In tr, this message translates to:
  /// **'ver'**
  String get lifeBreathingPhaseExhale;

  /// No description provided for @lifeBreathingRhythm.
  ///
  /// In tr, this message translates to:
  /// **'RİTİM'**
  String get lifeBreathingRhythm;

  /// No description provided for @lifeBreathingPatternBox.
  ///
  /// In tr, this message translates to:
  /// **'box'**
  String get lifeBreathingPatternBox;

  /// No description provided for @lifeBreathingPatternCalm.
  ///
  /// In tr, this message translates to:
  /// **'sakin'**
  String get lifeBreathingPatternCalm;

  /// No description provided for @lifeBreathingPatternBalance.
  ///
  /// In tr, this message translates to:
  /// **'denge'**
  String get lifeBreathingPatternBalance;

  /// No description provided for @lifeBreathingPatternLong.
  ///
  /// In tr, this message translates to:
  /// **'uzun'**
  String get lifeBreathingPatternLong;

  /// No description provided for @lifeBreathingPause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get lifeBreathingPause;

  /// No description provided for @lifeBreathingResume.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get lifeBreathingResume;

  /// No description provided for @lifeCharacterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Karakter çiftliği.'**
  String get lifeCharacterTitle;

  /// No description provided for @lifeCharacterAvgLast30d.
  ///
  /// In tr, this message translates to:
  /// **'ORTALAMA · SON 30G'**
  String get lifeCharacterAvgLast30d;

  /// No description provided for @lifeCharacterFooter.
  ///
  /// In tr, this message translates to:
  /// **'Trait skorları journal, alışkanlık, finans ve mood verisinin korelasyonundan otomatik hesaplanır. Elle değiştirilemez — yaşayarak değişir.'**
  String get lifeCharacterFooter;

  /// No description provided for @lifeFreedomTitle.
  ///
  /// In tr, this message translates to:
  /// **'Özgürlüğe ne kadar?'**
  String get lifeFreedomTitle;

  /// No description provided for @lifeFreedomNetWorth.
  ///
  /// In tr, this message translates to:
  /// **'Net değer'**
  String get lifeFreedomNetWorth;

  /// No description provided for @lifeFreedomPassiveIncome.
  ///
  /// In tr, this message translates to:
  /// **'Pasif gelir'**
  String get lifeFreedomPassiveIncome;

  /// No description provided for @lifeFreedomPassiveIncomeDelta.
  ///
  /// In tr, this message translates to:
  /// **'/ ay · temettü + faiz'**
  String get lifeFreedomPassiveIncomeDelta;

  /// No description provided for @lifeFreedomMonthlySpendLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ayda harcamak istediğin'**
  String get lifeFreedomMonthlySpendLabel;

  /// No description provided for @lifeFreedomAssumptions.
  ///
  /// In tr, this message translates to:
  /// **'VARSAYIMLAR'**
  String get lifeFreedomAssumptions;

  /// No description provided for @lifeFreedomAssumptionMonthlyDca.
  ///
  /// In tr, this message translates to:
  /// **'Aylık DCA'**
  String get lifeFreedomAssumptionMonthlyDca;

  /// No description provided for @lifeFreedomAssumptionExpectedReturn.
  ///
  /// In tr, this message translates to:
  /// **'Beklenen yıllık getiri'**
  String get lifeFreedomAssumptionExpectedReturn;

  /// No description provided for @lifeFreedomAssumptionInflation.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyon'**
  String get lifeFreedomAssumptionInflation;

  /// No description provided for @lifeFreedomAssumptionSafeWithdrawal.
  ///
  /// In tr, this message translates to:
  /// **'Güvenli çekim'**
  String get lifeFreedomAssumptionSafeWithdrawal;

  /// No description provided for @lifeFreedomAssumptionTargetCapital.
  ///
  /// In tr, this message translates to:
  /// **'Hedef sermaye'**
  String get lifeFreedomAssumptionTargetCapital;

  /// No description provided for @lifeFreedomDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir tahmindir, yatırım tavsiyesi değildir. Modeli varsayımlardan ayarlayabilirsin.'**
  String get lifeFreedomDisclaimer;

  /// No description provided for @lifeGratitudeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün şükranı.'**
  String get lifeGratitudeTitle;

  /// No description provided for @lifeGratitudePrompt.
  ///
  /// In tr, this message translates to:
  /// **'\"Bugün için 3 şey...\"'**
  String get lifeGratitudePrompt;

  /// No description provided for @lifeGratitudeHint1.
  ///
  /// In tr, this message translates to:
  /// **'İlk şey...'**
  String get lifeGratitudeHint1;

  /// No description provided for @lifeGratitudeHint2.
  ///
  /// In tr, this message translates to:
  /// **'İkinci şey...'**
  String get lifeGratitudeHint2;

  /// No description provided for @lifeGratitudeHint3.
  ///
  /// In tr, this message translates to:
  /// **'Üçüncü şey...'**
  String get lifeGratitudeHint3;

  /// No description provided for @lifeGratitudeSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get lifeGratitudeSkip;

  /// No description provided for @lifeGratitudeSaved.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün şükranı kaydedildi.'**
  String get lifeGratitudeSaved;

  /// No description provided for @lifeGratitudeLast7DaysPattern.
  ///
  /// In tr, this message translates to:
  /// **'SON 7 GÜNÜN ÖRÜNTÜSÜ'**
  String get lifeGratitudeLast7DaysPattern;

  /// No description provided for @lifeVisionYear1.
  ///
  /// In tr, this message translates to:
  /// **'1 yıl sonra.'**
  String get lifeVisionYear1;

  /// No description provided for @lifeVisionYear3.
  ///
  /// In tr, this message translates to:
  /// **'3 yıl sonra.'**
  String get lifeVisionYear3;

  /// No description provided for @lifeVisionYear5.
  ///
  /// In tr, this message translates to:
  /// **'5 yıl sonra.'**
  String get lifeVisionYear5;

  /// No description provided for @lifeVisionYear10.
  ///
  /// In tr, this message translates to:
  /// **'10 yıl sonra.'**
  String get lifeVisionYear10;

  /// No description provided for @lifeVisionEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get lifeVisionEdit;

  /// No description provided for @lifeVisionChipFamily.
  ///
  /// In tr, this message translates to:
  /// **'+ aile'**
  String get lifeVisionChipFamily;

  /// No description provided for @lifeVisionChipPlace.
  ///
  /// In tr, this message translates to:
  /// **'+ yer'**
  String get lifeVisionChipPlace;

  /// No description provided for @lifeVisionChipWork.
  ///
  /// In tr, this message translates to:
  /// **'+ iş'**
  String get lifeVisionChipWork;

  /// No description provided for @lifeVisionChipHabit.
  ///
  /// In tr, this message translates to:
  /// **'+ alışkanlık'**
  String get lifeVisionChipHabit;

  /// No description provided for @lifeVisionChipRelationship.
  ///
  /// In tr, this message translates to:
  /// **'+ ilişki'**
  String get lifeVisionChipRelationship;

  /// No description provided for @lifeVisionFooter.
  ///
  /// In tr, this message translates to:
  /// **'Vizyon, hedeflerini ve hizalama panelini besler. Hedef hizalamayı gör →'**
  String get lifeVisionFooter;

  /// No description provided for @lifeProjectDetailHeader.
  ///
  /// In tr, this message translates to:
  /// **'PROJE DETAYI'**
  String get lifeProjectDetailHeader;

  /// No description provided for @lifeProjectStatus.
  ///
  /// In tr, this message translates to:
  /// **'DURUM'**
  String get lifeProjectStatus;

  /// No description provided for @lifeProjectCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get lifeProjectCompleted;

  /// No description provided for @lifeProjectInProgress.
  ///
  /// In tr, this message translates to:
  /// **'Devam ediyor'**
  String get lifeProjectInProgress;

  /// No description provided for @lifeProjectMilestones.
  ///
  /// In tr, this message translates to:
  /// **'MİLESTONE\'LAR'**
  String get lifeProjectMilestones;

  /// No description provided for @lifeProjectRequiredResources.
  ///
  /// In tr, this message translates to:
  /// **'GEREKEN KAYNAKLAR'**
  String get lifeProjectRequiredResources;

  /// No description provided for @miscVehicleTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Alanlar · Araç'**
  String get miscVehicleTopBarLabel;

  /// No description provided for @miscVehicleHubChip.
  ///
  /// In tr, this message translates to:
  /// **'+ Yakıt / Servis / Şablon'**
  String get miscVehicleHubChip;

  /// No description provided for @miscVehiclePillToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get miscVehiclePillToday;

  /// No description provided for @miscVehiclePillService.
  ///
  /// In tr, this message translates to:
  /// **'Servis'**
  String get miscVehiclePillService;

  /// No description provided for @miscVehiclePillInsurance.
  ///
  /// In tr, this message translates to:
  /// **'Sigorta'**
  String get miscVehiclePillInsurance;

  /// No description provided for @miscVehiclePillFuel.
  ///
  /// In tr, this message translates to:
  /// **'Yakıt'**
  String get miscVehiclePillFuel;

  /// No description provided for @miscVehiclePillCost.
  ///
  /// In tr, this message translates to:
  /// **'Maliyet'**
  String get miscVehiclePillCost;

  /// No description provided for @miscVehiclePillVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Araçlar'**
  String get miscVehiclePillVehicles;

  /// No description provided for @miscVehicleHubSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Araç · Ekle'**
  String get miscVehicleHubSheetTitle;

  /// No description provided for @miscVehicleHubSheetSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yakıt, servis, gider veya bakım şablonu ekle.'**
  String get miscVehicleHubSheetSubtitle;

  /// No description provided for @miscVehicleSectionQuickAdd.
  ///
  /// In tr, this message translates to:
  /// **'HIZLI EKLE'**
  String get miscVehicleSectionQuickAdd;

  /// No description provided for @miscVehicleQuickFuelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yakıt dolumu'**
  String get miscVehicleQuickFuelTitle;

  /// No description provided for @miscVehicleQuickFuelSub.
  ///
  /// In tr, this message translates to:
  /// **'Litre, fiyat, istasyon'**
  String get miscVehicleQuickFuelSub;

  /// No description provided for @miscVehicleQuickServiceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Servis kaydı'**
  String get miscVehicleQuickServiceTitle;

  /// No description provided for @miscVehicleQuickServiceSub.
  ///
  /// In tr, this message translates to:
  /// **'Yağ, filtre, parça'**
  String get miscVehicleQuickServiceSub;

  /// No description provided for @miscVehicleQuickExpenseTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gider'**
  String get miscVehicleQuickExpenseTitle;

  /// No description provided for @miscVehicleQuickExpenseSub.
  ///
  /// In tr, this message translates to:
  /// **'Otopark, köprü, sigorta'**
  String get miscVehicleQuickExpenseSub;

  /// No description provided for @miscVehicleSectionTemplates.
  ///
  /// In tr, this message translates to:
  /// **'BAKIM ŞABLONLARI'**
  String get miscVehicleSectionTemplates;

  /// No description provided for @miscVehicleTplScheduleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Servis takvimi'**
  String get miscVehicleTplScheduleTitle;

  /// No description provided for @miscVehicleTplScheduleSub.
  ///
  /// In tr, this message translates to:
  /// **'10K/20K/40K/60K km · standart'**
  String get miscVehicleTplScheduleSub;

  /// No description provided for @miscVehicleTplByFuelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yakıt tipine göre'**
  String get miscVehicleTplByFuelTitle;

  /// No description provided for @miscVehicleTplByFuelSub.
  ///
  /// In tr, this message translates to:
  /// **'Benzinli, dizel, hybrid/EV özel'**
  String get miscVehicleTplByFuelSub;

  /// No description provided for @miscVehicleTplSeasonalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sezonluk hazırlık'**
  String get miscVehicleTplSeasonalTitle;

  /// No description provided for @miscVehicleTplSeasonalSub.
  ///
  /// In tr, this message translates to:
  /// **'Kış (Ekim) · Yaz (Mart)'**
  String get miscVehicleTplSeasonalSub;

  /// No description provided for @miscVehicleKpiConsumption.
  ///
  /// In tr, this message translates to:
  /// **'TÜKETİM'**
  String get miscVehicleKpiConsumption;

  /// No description provided for @miscVehicleKpiConsumptionSub.
  ///
  /// In tr, this message translates to:
  /// **'son 30 gün ort.'**
  String get miscVehicleKpiConsumptionSub;

  /// No description provided for @miscVehicleKpiThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'BU AY'**
  String get miscVehicleKpiThisMonth;

  /// No description provided for @miscVehicleKpiMonthly.
  ///
  /// In tr, this message translates to:
  /// **'AYLIK'**
  String get miscVehicleKpiMonthly;

  /// No description provided for @miscVehicleKpiMonthlySub.
  ///
  /// In tr, this message translates to:
  /// **'yakıt + servis'**
  String get miscVehicleKpiMonthlySub;

  /// No description provided for @miscProgramsTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Programlar'**
  String get miscProgramsTopBarLabel;

  /// No description provided for @miscProgramsHeroSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Çok günlük yapı, kademeli evrim. Tek bir habit\'tan çok daha derin bir değişim.'**
  String get miscProgramsHeroSubtitle;

  /// No description provided for @miscSectionActive.
  ///
  /// In tr, this message translates to:
  /// **'AKTİF'**
  String get miscSectionActive;

  /// No description provided for @miscProgramUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmiyor'**
  String get miscProgramUnknown;

  /// No description provided for @miscProgramsSectionLibrary.
  ///
  /// In tr, this message translates to:
  /// **'KÜTÜPHANE'**
  String get miscProgramsSectionLibrary;

  /// No description provided for @miscProgramDayCounter.
  ///
  /// In tr, this message translates to:
  /// **'Gün {currentDay} / {total}'**
  String miscProgramDayCounter(Object currentDay, Object total);

  /// No description provided for @miscProgramDurationDays.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün'**
  String miscProgramDurationDays(Object days);

  /// No description provided for @miscProgramCtaActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get miscProgramCtaActive;

  /// No description provided for @miscProgramStart.
  ///
  /// In tr, this message translates to:
  /// **'Programa Başla'**
  String get miscProgramStart;

  /// No description provided for @miscProgramStartedSnack.
  ///
  /// In tr, this message translates to:
  /// **'✓ \"{name}\" programına başladın'**
  String miscProgramStartedSnack(Object name);

  /// No description provided for @miscLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yüklenemedi: {error}'**
  String miscLoadFailed(Object error);

  /// No description provided for @miscProgramDetailTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Program'**
  String get miscProgramDetailTopBarLabel;

  /// No description provided for @miscProgramDayProgressPill.
  ///
  /// In tr, this message translates to:
  /// **'Gün {currentDay} · {completed}/{total}'**
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  );

  /// No description provided for @miscProgramResumedSnack.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" devam ediyor'**
  String miscProgramResumedSnack(Object name);

  /// No description provided for @miscProgramDayDoneWithRoutines.
  ///
  /// In tr, this message translates to:
  /// **'✓ Gün {day} tamamlandı · {count} yeni rutin eklendi'**
  String miscProgramDayDoneWithRoutines(Object day, Object count);

  /// No description provided for @miscProgramDayDone.
  ///
  /// In tr, this message translates to:
  /// **'✓ Gün {day} tamamlandı'**
  String miscProgramDayDone(Object day);

  /// No description provided for @miscProgramRestartedSnack.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" yeniden başlatıldı'**
  String miscProgramRestartedSnack(Object name);

  /// No description provided for @miscProgramStartedSnackDetail.
  ///
  /// In tr, this message translates to:
  /// **'✓ \"{name}\" programına başladın'**
  String miscProgramStartedSnackDetail(Object name);

  /// No description provided for @miscProgramStartButton.
  ///
  /// In tr, this message translates to:
  /// **'Programa Başla'**
  String get miscProgramStartButton;

  /// No description provided for @miscProgramSectionDays.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLER'**
  String get miscProgramSectionDays;

  /// No description provided for @miscProgramPauseButton.
  ///
  /// In tr, this message translates to:
  /// **'Programı duraklat'**
  String get miscProgramPauseButton;

  /// No description provided for @miscProgramPausedSnack.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" duraklatıldı — istediğin zaman devam et'**
  String miscProgramPausedSnack(Object name);

  /// No description provided for @miscProgramAbandonTitle.
  ///
  /// In tr, this message translates to:
  /// **'Programı bırak?'**
  String get miscProgramAbandonTitle;

  /// No description provided for @miscProgramAbandonBody.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" durdurulacak. İlerlemen kayıtlı kalır, yeniden başlayabilirsin.'**
  String miscProgramAbandonBody(Object name);

  /// No description provided for @miscCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get miscCancel;

  /// No description provided for @miscProgramAbandonConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bırak'**
  String get miscProgramAbandonConfirm;

  /// No description provided for @miscProgramStoppedSnack.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" durduruldu'**
  String miscProgramStoppedSnack(Object name);

  /// No description provided for @miscProgramAbandonFooter.
  ///
  /// In tr, this message translates to:
  /// **'Programı bırak'**
  String get miscProgramAbandonFooter;

  /// No description provided for @miscProgramDayLabel.
  ///
  /// In tr, this message translates to:
  /// **'Gün {day}'**
  String miscProgramDayLabel(Object day);

  /// No description provided for @miscProgramPausedBadge.
  ///
  /// In tr, this message translates to:
  /// **'DURAKLATILDI'**
  String get miscProgramPausedBadge;

  /// No description provided for @miscProgramPausedBannerBody.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" şu an duraklatılmış. İstediğin zaman devam et — kaldığın günden başlayacaksın, kaybolan gün yok.'**
  String miscProgramPausedBannerBody(Object name);

  /// No description provided for @miscProgramResumeButton.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get miscProgramResumeButton;

  /// No description provided for @miscProgramTodayDayBadge.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜN — GÜN {day}'**
  String miscProgramTodayDayBadge(Object day);

  /// No description provided for @miscProgramTodayDone.
  ///
  /// In tr, this message translates to:
  /// **'Bugün tamamlandı ✓'**
  String get miscProgramTodayDone;

  /// No description provided for @miscProgramCompleteToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugünü tamamla'**
  String get miscProgramCompleteToday;

  /// No description provided for @miscProgramFinishedBadge.
  ///
  /// In tr, this message translates to:
  /// **'TAMAMLANDI'**
  String get miscProgramFinishedBadge;

  /// No description provided for @miscProgramDaysCompleted.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün tamamlandı 🎉'**
  String miscProgramDaysCompleted(Object days);

  /// No description provided for @miscProgramCreateOwnRoutine.
  ///
  /// In tr, this message translates to:
  /// **'Smart Builder\'da kendi rutinini yap'**
  String get miscProgramCreateOwnRoutine;

  /// No description provided for @miscProgramRestartButton.
  ///
  /// In tr, this message translates to:
  /// **'Programı tekrar başlat'**
  String get miscProgramRestartButton;

  /// No description provided for @miscProgramWeeklyLetterBadge.
  ///
  /// In tr, this message translates to:
  /// **'HAFTA {week} · MEKTUBUN'**
  String miscProgramWeeklyLetterBadge(Object week);

  /// No description provided for @miscProgramLetterPreparing.
  ///
  /// In tr, this message translates to:
  /// **'Mektubun hazırlanıyor…'**
  String get miscProgramLetterPreparing;

  /// No description provided for @miscZRaporuTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Z-Raporu'**
  String get miscZRaporuTopBarLabel;

  /// No description provided for @miscZRaporuReportCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} rapor'**
  String miscZRaporuReportCount(Object count);

  /// No description provided for @miscZRaporuTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Z-Raporu'**
  String get miscZRaporuTitle;

  /// No description provided for @miscZRaporuSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'5 dakikada gününü özetle'**
  String get miscZRaporuSubtitle;

  /// No description provided for @miscZRaporuMicroTip.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Z-Raporun tutarlılığını artır! Son 7 günde 4 rapor gönderdin.'**
  String get miscZRaporuMicroTip;

  /// No description provided for @miscZRaporuRecording.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yapılıyor...'**
  String get miscZRaporuRecording;

  /// No description provided for @miscZRaporuTapToSpeak.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmak için bas'**
  String get miscZRaporuTapToSpeak;

  /// No description provided for @miscZRaporuTextHint.
  ///
  /// In tr, this message translates to:
  /// **'Veya buraya yazın...'**
  String get miscZRaporuTextHint;

  /// No description provided for @miscZRaporuExtractFields.
  ///
  /// In tr, this message translates to:
  /// **'Çıkarılacak alanlar'**
  String get miscZRaporuExtractFields;

  /// No description provided for @miscZRaporuModuleHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get miscZRaporuModuleHealth;

  /// No description provided for @miscZRaporuModuleFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get miscZRaporuModuleFinance;

  /// No description provided for @miscZRaporuModuleEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get miscZRaporuModuleEducation;

  /// No description provided for @miscZRaporuModuleLife.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam'**
  String get miscZRaporuModuleLife;

  /// No description provided for @miscZRaporuSubmit.
  ///
  /// In tr, this message translates to:
  /// **'Raporumu Gönder'**
  String get miscZRaporuSubmit;

  /// No description provided for @miscZRaporuExtractedData.
  ///
  /// In tr, this message translates to:
  /// **'Çıkarılan Veriler'**
  String get miscZRaporuExtractedData;

  /// No description provided for @miscZRaporuPreviousReports.
  ///
  /// In tr, this message translates to:
  /// **'Önceki Raporlar'**
  String get miscZRaporuPreviousReports;

  /// No description provided for @miscZRaporuDataExtractedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} veri çıkarıldı'**
  String miscZRaporuDataExtractedCount(Object count);

  /// No description provided for @miscZRaporuEnterTextOrRecord.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen metin girin veya kayıt yapın'**
  String get miscZRaporuEnterTextOrRecord;

  /// No description provided for @miscZRaporuProcessing.
  ///
  /// In tr, this message translates to:
  /// **'Rapor işleniyor...'**
  String get miscZRaporuProcessing;

  /// No description provided for @miscPaywallDisclaimerHeader.
  ///
  /// In tr, this message translates to:
  /// **'BİLGİLENDİRME'**
  String get miscPaywallDisclaimerHeader;

  /// No description provided for @miscPaywallDisclaimerBody.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik, dönem sonunda otomatik yenilenir; istediğin an iptal edebilirsin. Ödeme App Store / Google Play üzerinden alınır. '**
  String get miscPaywallDisclaimerBody;

  /// No description provided for @miscPaywallRightOfWithdrawal.
  ///
  /// In tr, this message translates to:
  /// **'Cayma hakkı'**
  String get miscPaywallRightOfWithdrawal;

  /// No description provided for @miscPaywallTermsOfUse.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım koşulları'**
  String get miscPaywallTermsOfUse;

  /// No description provided for @miscPaywallPrivacyNotice.
  ///
  /// In tr, this message translates to:
  /// **'KVKK aydınlatma'**
  String get miscPaywallPrivacyNotice;

  /// No description provided for @miscPaywallFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz'**
  String get miscPaywallFree;

  /// No description provided for @miscPaywallProductUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen ürün şu anda mağazadan getirilemiyor. Birkaç saniye sonra tekrar deneyin.'**
  String get miscPaywallProductUnavailable;

  /// No description provided for @miscPaywallPurchasePending.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma onay bekliyor. Onaylandığında bilgilendirileceksin.'**
  String get miscPaywallPurchasePending;

  /// No description provided for @miscPaywallRestoreFailed.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme başarısız: {error}'**
  String miscPaywallRestoreFailed(Object error);

  /// No description provided for @miscPaywallPurchaseFailed.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma başarısız: {error}'**
  String miscPaywallPurchaseFailed(Object error);

  /// No description provided for @miscPaywallLockedTitle.
  ///
  /// In tr, this message translates to:
  /// **'{domain} Premium bir özellik'**
  String miscPaywallLockedTitle(Object domain);

  /// No description provided for @miscPaywallLockedBody.
  ///
  /// In tr, this message translates to:
  /// **'Tüm alanların kilidini açmak ve gelişmiş analitiğe erişmek için aboneliğini başlat.'**
  String get miscPaywallLockedBody;

  /// No description provided for @miscPaywallUpgrade.
  ///
  /// In tr, this message translates to:
  /// **'Yükselt'**
  String get miscPaywallUpgrade;

  /// No description provided for @miscWeeklyTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · Refleksiyon'**
  String get miscWeeklyTopBarLabel;

  /// No description provided for @miscWeeklyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Z-Raporu'**
  String get miscWeeklyTitle;

  /// No description provided for @miscWeeklySectionEssence.
  ///
  /// In tr, this message translates to:
  /// **'BU HAFTANIN ÖZÜ'**
  String get miscWeeklySectionEssence;

  /// No description provided for @miscWeeklyCardMood.
  ///
  /// In tr, this message translates to:
  /// **'Mood ortalama'**
  String get miscWeeklyCardMood;

  /// No description provided for @miscWeeklyCardFocus.
  ///
  /// In tr, this message translates to:
  /// **'Odak saati'**
  String get miscWeeklyCardFocus;

  /// No description provided for @miscWeeklyCardHabit.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlık'**
  String get miscWeeklyCardHabit;

  /// No description provided for @miscWeeklyCardAlignment.
  ///
  /// In tr, this message translates to:
  /// **'Hizalama'**
  String get miscWeeklyCardAlignment;

  /// No description provided for @miscWeeklyAiRoleTag.
  ///
  /// In tr, this message translates to:
  /// **'REFLEKSİYON · YAPAY ZEKA'**
  String get miscWeeklyAiRoleTag;

  /// No description provided for @miscWeeklySectionRetreat.
  ///
  /// In tr, this message translates to:
  /// **'3 SORULUK İNZİVA'**
  String get miscWeeklySectionRetreat;

  /// No description provided for @miscWeeklyQuestion1Label.
  ///
  /// In tr, this message translates to:
  /// **'soru 1'**
  String get miscWeeklyQuestion1Label;

  /// No description provided for @miscWeeklyQuestion2Label.
  ///
  /// In tr, this message translates to:
  /// **'soru 2'**
  String get miscWeeklyQuestion2Label;

  /// No description provided for @miscWeeklyQuestion3Label.
  ///
  /// In tr, this message translates to:
  /// **'soru 3'**
  String get miscWeeklyQuestion3Label;

  /// No description provided for @miscWeeklySectionThemes.
  ///
  /// In tr, this message translates to:
  /// **'TEMA BULUTLARI (SON 30G)'**
  String get miscWeeklySectionThemes;

  /// No description provided for @miscWeeklySaveReport.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık raporu kaydet'**
  String get miscWeeklySaveReport;

  /// No description provided for @miscWeeklyPastReports.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş raporlar (28)'**
  String get miscWeeklyPastReports;

  /// No description provided for @miscErrorStateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti'**
  String get miscErrorStateTitle;

  /// No description provided for @onboardingConsentDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Son onaylar'**
  String get onboardingConsentDialogTitle;

  /// No description provided for @onboardingConsentIntro.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS\'u kullanmaya başlamadan önce şu onayları alıyoruz:'**
  String get onboardingConsentIntro;

  /// No description provided for @onboardingConsentPrivacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik politikasını okudum ve kabul ediyorum'**
  String get onboardingConsentPrivacyTitle;

  /// No description provided for @onboardingConsentPrivacyLink.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik politikasını oku'**
  String get onboardingConsentPrivacyLink;

  /// No description provided for @onboardingConsentTermsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım koşullarını kabul ediyorum'**
  String get onboardingConsentTermsTitle;

  /// No description provided for @onboardingConsentTermsLink.
  ///
  /// In tr, this message translates to:
  /// **'Koşulları oku'**
  String get onboardingConsentTermsLink;

  /// No description provided for @onboardingConsentAiTitle.
  ///
  /// In tr, this message translates to:
  /// **'AI özelliklerini etkinleştir (Google Gemini\'ya soru gönderilir)'**
  String get onboardingConsentAiTitle;

  /// No description provided for @onboardingConsentAiHint.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş verin AI eğitiminde KULLANILMAZ. Sonra Ben → Gizlilik\'ten kapatabilirsin.'**
  String get onboardingConsentAiHint;

  /// No description provided for @onboardingConsentSyncTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bulut senkronizasyonu (opsiyonel)'**
  String get onboardingConsentSyncTitle;

  /// No description provided for @onboardingConsentSyncHint.
  ///
  /// In tr, this message translates to:
  /// **'Cihazlar arası senkron için. İstemezsen kapalı bırak.'**
  String get onboardingConsentSyncHint;

  /// No description provided for @onboardingConsentCancelButton.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get onboardingConsentCancelButton;

  /// No description provided for @onboardingConsentConfirmButton.
  ///
  /// In tr, this message translates to:
  /// **'Onayla & Başla'**
  String get onboardingConsentConfirmButton;

  /// No description provided for @onboardingRecoTopBar.
  ///
  /// In tr, this message translates to:
  /// **'Senin için öneri'**
  String get onboardingRecoTopBar;

  /// No description provided for @onboardingRecoTitle.
  ///
  /// In tr, this message translates to:
  /// **'Nereden başlayalım?'**
  String get onboardingRecoTitle;

  /// No description provided for @onboardingRecoSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir alan seç — bilim-destekli bir başlangıç seti önereyim.'**
  String get onboardingRecoSubtitle;

  /// No description provided for @onboardingRecoFocusSleep.
  ///
  /// In tr, this message translates to:
  /// **'Daha iyi uyku'**
  String get onboardingRecoFocusSleep;

  /// No description provided for @onboardingRecoFocusFitness.
  ///
  /// In tr, this message translates to:
  /// **'Hareket'**
  String get onboardingRecoFocusFitness;

  /// No description provided for @onboardingRecoFocusMind.
  ///
  /// In tr, this message translates to:
  /// **'Zihin / stres'**
  String get onboardingRecoFocusMind;

  /// No description provided for @onboardingRecoFocusLearning.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenme / odak'**
  String get onboardingRecoFocusLearning;

  /// No description provided for @onboardingRecoFocusNutrition.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme'**
  String get onboardingRecoFocusNutrition;

  /// No description provided for @onboardingRecoFocusNewHabit.
  ///
  /// In tr, this message translates to:
  /// **'Yeni alışkanlık'**
  String get onboardingRecoFocusNewHabit;

  /// No description provided for @onboardingRecoSeededNote.
  ///
  /// In tr, this message translates to:
  /// **'Onboarding cevaplarına göre seçildi — istersen değiştir.'**
  String get onboardingRecoSeededNote;

  /// No description provided for @onboardingRecoDailyTimeLabel.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLÜK ZAMAN'**
  String get onboardingRecoDailyTimeLabel;

  /// No description provided for @onboardingRecoTimeLow.
  ///
  /// In tr, this message translates to:
  /// **'Az · 5 dk'**
  String get onboardingRecoTimeLow;

  /// No description provided for @onboardingRecoTimeMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta · 15 dk'**
  String get onboardingRecoTimeMedium;

  /// No description provided for @onboardingRecoTimeHigh.
  ///
  /// In tr, this message translates to:
  /// **'Bol · 45 dk'**
  String get onboardingRecoTimeHigh;

  /// No description provided for @onboardingRecoStructureTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rehberli program istiyorum'**
  String get onboardingRecoStructureTitle;

  /// No description provided for @onboardingRecoStructureSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Çok günlü, kademeli bir yolculuk ekler.'**
  String get onboardingRecoStructureSubtitle;

  /// No description provided for @onboardingRecoForYouLabel.
  ///
  /// In tr, this message translates to:
  /// **'SENİN İÇİN'**
  String get onboardingRecoForYouLabel;

  /// No description provided for @onboardingRecoProgramLabel.
  ///
  /// In tr, this message translates to:
  /// **'PROGRAM'**
  String get onboardingRecoProgramLabel;

  /// No description provided for @onboardingRecoProgramSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Rehberli yolculuk'**
  String get onboardingRecoProgramSubtitle;

  /// No description provided for @onboardingRecoRoutinesLabel.
  ///
  /// In tr, this message translates to:
  /// **'RUTİNLER'**
  String get onboardingRecoRoutinesLabel;

  /// No description provided for @onboardingRecoAddAllButton.
  ///
  /// In tr, this message translates to:
  /// **'Hepsini ekle'**
  String get onboardingRecoAddAllButton;

  /// No description provided for @onboardingRecoSkip.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik geç'**
  String get onboardingRecoSkip;

  /// No description provided for @onboardingPersonaHeaderLabel.
  ///
  /// In tr, this message translates to:
  /// **'KİMLİK SEÇİMİ'**
  String get onboardingPersonaHeaderLabel;

  /// No description provided for @onboardingPersonaTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sen kimsin?'**
  String get onboardingPersonaTitle;

  /// No description provided for @onboardingPersonaSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Seçimin LifeOS\'u senin etrafında kurar — dashboard\'lar, varsayılan hedefler ve AI önerileri buna göre şekillenir.'**
  String get onboardingPersonaSubtitle;

  /// No description provided for @onboardingPersonaConfirmEmpty.
  ///
  /// In tr, this message translates to:
  /// **'BİR KİMLİK SEÇ'**
  String get onboardingPersonaConfirmEmpty;

  /// No description provided for @onboardingPersonaConfirmSelected.
  ///
  /// In tr, this message translates to:
  /// **'KİMLİĞİMİ ONAYLA →'**
  String get onboardingPersonaConfirmSelected;

  /// No description provided for @onboardingPersonaAthleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sporcu'**
  String get onboardingPersonaAthleteTitle;

  /// No description provided for @onboardingPersonaAthleteTagline.
  ///
  /// In tr, this message translates to:
  /// **'Performans, recovery, antrenman'**
  String get onboardingPersonaAthleteTagline;

  /// No description provided for @onboardingPersonaProfessionalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profesyonel'**
  String get onboardingPersonaProfessionalTitle;

  /// No description provided for @onboardingPersonaProfessionalTagline.
  ///
  /// In tr, this message translates to:
  /// **'Verimlilik, finans, denge'**
  String get onboardingPersonaProfessionalTagline;

  /// No description provided for @onboardingPersonaStudentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci'**
  String get onboardingPersonaStudentTitle;

  /// No description provided for @onboardingPersonaStudentTagline.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma, flashcard, focus'**
  String get onboardingPersonaStudentTagline;

  /// No description provided for @onboardingPersonaParentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn'**
  String get onboardingPersonaParentTitle;

  /// No description provided for @onboardingPersonaParentTagline.
  ///
  /// In tr, this message translates to:
  /// **'Aile, rutin, planlama'**
  String get onboardingPersonaParentTagline;

  /// No description provided for @onboardingPersonaRetireeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Emekli'**
  String get onboardingPersonaRetireeTitle;

  /// No description provided for @onboardingPersonaRetireeTagline.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık, sosyal, hobi'**
  String get onboardingPersonaRetireeTagline;

  /// No description provided for @onboardingPersonaEntrepreneurTitle.
  ///
  /// In tr, this message translates to:
  /// **'Girişimci'**
  String get onboardingPersonaEntrepreneurTitle;

  /// No description provided for @onboardingPersonaEntrepreneurTagline.
  ///
  /// In tr, this message translates to:
  /// **'OKR, metric, growth'**
  String get onboardingPersonaEntrepreneurTagline;

  /// No description provided for @onboardingPersonaCustomTitle.
  ///
  /// In tr, this message translates to:
  /// **'Özel'**
  String get onboardingPersonaCustomTitle;

  /// No description provided for @onboardingPersonaCustomTagline.
  ///
  /// In tr, this message translates to:
  /// **'Tüm dashboard\'lar açık, sen kur'**
  String get onboardingPersonaCustomTagline;

  /// No description provided for @onboardingHealthAppBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık Kimliği'**
  String get onboardingHealthAppBarTitle;

  /// No description provided for @onboardingHealthStep1Title.
  ///
  /// In tr, this message translates to:
  /// **'Temel Bilgiler'**
  String get onboardingHealthStep1Title;

  /// No description provided for @onboardingHealthStep1Desc.
  ///
  /// In tr, this message translates to:
  /// **'BMR ve TDEE\'ni doğru hesaplamak için bunlara ihtiyacımız var.'**
  String get onboardingHealthStep1Desc;

  /// No description provided for @onboardingHealthFillAllError.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen tüm alanları doldur'**
  String get onboardingHealthFillAllError;

  /// No description provided for @onboardingHealthGenderMale.
  ///
  /// In tr, this message translates to:
  /// **'Erkek'**
  String get onboardingHealthGenderMale;

  /// No description provided for @onboardingHealthGenderFemale.
  ///
  /// In tr, this message translates to:
  /// **'Kadın'**
  String get onboardingHealthGenderFemale;

  /// No description provided for @onboardingHealthFieldAge.
  ///
  /// In tr, this message translates to:
  /// **'Yaş'**
  String get onboardingHealthFieldAge;

  /// No description provided for @onboardingHealthFieldHeight.
  ///
  /// In tr, this message translates to:
  /// **'Boy'**
  String get onboardingHealthFieldHeight;

  /// No description provided for @onboardingHealthFieldWeight.
  ///
  /// In tr, this message translates to:
  /// **'Kilo'**
  String get onboardingHealthFieldWeight;

  /// No description provided for @onboardingHealthStep2Title.
  ///
  /// In tr, this message translates to:
  /// **'Tıbbi Geçmiş'**
  String get onboardingHealthStep2Title;

  /// No description provided for @onboardingHealthStep2Desc.
  ///
  /// In tr, this message translates to:
  /// **'Aktif bir rahatsızlık, alerji veya ilaç var mı?'**
  String get onboardingHealthStep2Desc;

  /// No description provided for @onboardingHealthAddMedicalItem.
  ///
  /// In tr, this message translates to:
  /// **'Tıbbi Öğe Ekle (Opsiyonel)'**
  String get onboardingHealthAddMedicalItem;

  /// No description provided for @onboardingHealthStep3Title.
  ///
  /// In tr, this message translates to:
  /// **'Birincil Hedef'**
  String get onboardingHealthStep3Title;

  /// No description provided for @onboardingHealthStep3Desc.
  ///
  /// In tr, this message translates to:
  /// **'Neyi başarmaya çalışıyorsun?'**
  String get onboardingHealthStep3Desc;

  /// No description provided for @onboardingHealthGoalCut.
  ///
  /// In tr, this message translates to:
  /// **'Yağ Yakımı'**
  String get onboardingHealthGoalCut;

  /// No description provided for @onboardingHealthGoalBulk.
  ///
  /// In tr, this message translates to:
  /// **'Kütle Artışı'**
  String get onboardingHealthGoalBulk;

  /// No description provided for @onboardingHealthGoalMaintain.
  ///
  /// In tr, this message translates to:
  /// **'Koruma'**
  String get onboardingHealthGoalMaintain;

  /// No description provided for @onboardingHealthGoalRecomp.
  ///
  /// In tr, this message translates to:
  /// **'Rekompozisyon'**
  String get onboardingHealthGoalRecomp;

  /// No description provided for @onboardingHealthStep4Title.
  ///
  /// In tr, this message translates to:
  /// **'Aktivite Seviyesi'**
  String get onboardingHealthStep4Title;

  /// No description provided for @onboardingHealthStep4Desc.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama ne kadar aktifsin?'**
  String get onboardingHealthStep4Desc;

  /// No description provided for @onboardingHealthActivitySedentary.
  ///
  /// In tr, this message translates to:
  /// **'Hareketsiz (1.2)'**
  String get onboardingHealthActivitySedentary;

  /// No description provided for @onboardingHealthActivityLight.
  ///
  /// In tr, this message translates to:
  /// **'Hafif (1.375)'**
  String get onboardingHealthActivityLight;

  /// No description provided for @onboardingHealthActivityModerate.
  ///
  /// In tr, this message translates to:
  /// **'Orta (1.55)'**
  String get onboardingHealthActivityModerate;

  /// No description provided for @onboardingHealthActivityActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif (1.725)'**
  String get onboardingHealthActivityActive;

  /// No description provided for @onboardingHealthStep5Title.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme Tercihi'**
  String get onboardingHealthStep5Title;

  /// No description provided for @onboardingHealthStep5Desc.
  ///
  /// In tr, this message translates to:
  /// **'Makro besinlerini nasıl dağıtmayı tercih edersin?'**
  String get onboardingHealthStep5Desc;

  /// No description provided for @onboardingHealthDietBalanced.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli'**
  String get onboardingHealthDietBalanced;

  /// No description provided for @onboardingHealthDietHighProtein.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek Protein'**
  String get onboardingHealthDietHighProtein;

  /// No description provided for @onboardingHealthDietLowCarb.
  ///
  /// In tr, this message translates to:
  /// **'Düşük Karbonhidrat'**
  String get onboardingHealthDietLowCarb;

  /// No description provided for @onboardingHealthStep6Title.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman Yapısı'**
  String get onboardingHealthStep6Title;

  /// No description provided for @onboardingHealthStep6Desc.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık antrenman bölümünü tanımla.'**
  String get onboardingHealthStep6Desc;

  /// No description provided for @onboardingHealthStep6Placeholder.
  ///
  /// In tr, this message translates to:
  /// **'Bölüm yapısı taslağı... Şimdilik İleri\'ye dokun.'**
  String get onboardingHealthStep6Placeholder;

  /// No description provided for @onboardingHealthStep7Title.
  ///
  /// In tr, this message translates to:
  /// **'Egzersiz Oluşturucu'**
  String get onboardingHealthStep7Title;

  /// No description provided for @onboardingHealthStep7Desc.
  ///
  /// In tr, this message translates to:
  /// **'Her gün için egzersizlerini seç.'**
  String get onboardingHealthStep7Desc;

  /// No description provided for @onboardingHealthStep7Placeholder.
  ///
  /// In tr, this message translates to:
  /// **'Rutin oluştur... Kardiyoya geçmek için İleri\'ye dokun'**
  String get onboardingHealthStep7Placeholder;

  /// No description provided for @onboardingHealthStep8Title.
  ///
  /// In tr, this message translates to:
  /// **'Kardiyo Hedefi'**
  String get onboardingHealthStep8Title;

  /// No description provided for @onboardingHealthStep8Desc.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık hedef dakika.'**
  String get onboardingHealthStep8Desc;

  /// No description provided for @onboardingHealthFieldMinPerWeek.
  ///
  /// In tr, this message translates to:
  /// **'Dakika / Hafta'**
  String get onboardingHealthFieldMinPerWeek;

  /// No description provided for @onboardingHealthStep9Title.
  ///
  /// In tr, this message translates to:
  /// **'Su Hedefi'**
  String get onboardingHealthStep9Title;

  /// No description provided for @onboardingHealthStep9Desc.
  ///
  /// In tr, this message translates to:
  /// **'Vücut ağırlığının her kg\'ı için 35ml öneriyoruz.'**
  String get onboardingHealthStep9Desc;

  /// No description provided for @onboardingHealthFieldMlPerDay.
  ///
  /// In tr, this message translates to:
  /// **'Ml / Gün'**
  String get onboardingHealthFieldMlPerDay;

  /// No description provided for @onboardingHealthStep10Title.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Hedefi'**
  String get onboardingHealthStep10Title;

  /// No description provided for @onboardingHealthStep10Desc.
  ///
  /// In tr, this message translates to:
  /// **'Gece başına 7-9 saat hedefle.'**
  String get onboardingHealthStep10Desc;

  /// No description provided for @onboardingHealthFieldHours.
  ///
  /// In tr, this message translates to:
  /// **'Saat'**
  String get onboardingHealthFieldHours;

  /// No description provided for @onboardingHealthStep11Title.
  ///
  /// In tr, this message translates to:
  /// **'Gözden Geçir & Motoru Kur'**
  String get onboardingHealthStep11Title;

  /// No description provided for @onboardingHealthStep11Desc.
  ///
  /// In tr, this message translates to:
  /// **'Hesaplanan referans değerlerin burada.'**
  String get onboardingHealthStep11Desc;

  /// No description provided for @onboardingHealthSummaryGoal.
  ///
  /// In tr, this message translates to:
  /// **'Hedef'**
  String get onboardingHealthSummaryGoal;

  /// No description provided for @onboardingHealthSummaryTargetCalories.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Kalori'**
  String get onboardingHealthSummaryTargetCalories;

  /// No description provided for @onboardingHealthSummaryProtein.
  ///
  /// In tr, this message translates to:
  /// **'Protein'**
  String get onboardingHealthSummaryProtein;

  /// No description provided for @onboardingHealthSummaryFat.
  ///
  /// In tr, this message translates to:
  /// **'Yağ'**
  String get onboardingHealthSummaryFat;

  /// No description provided for @onboardingHealthSummaryCarbs.
  ///
  /// In tr, this message translates to:
  /// **'Karbonhidrat'**
  String get onboardingHealthSummaryCarbs;

  /// No description provided for @onboardingHealthSubmitBuilding.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturuluyor...'**
  String get onboardingHealthSubmitBuilding;

  /// No description provided for @onboardingHealthSubmitButton.
  ///
  /// In tr, this message translates to:
  /// **'Kurulumu Tamamla'**
  String get onboardingHealthSubmitButton;

  /// No description provided for @onboardingWizardBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get onboardingWizardBack;

  /// No description provided for @onboardingFinanceAppBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Finans Kurulumu'**
  String get onboardingFinanceAppBarTitle;

  /// No description provided for @onboardingFinanceSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get onboardingFinanceSkip;

  /// No description provided for @onboardingFinanceStep1Title.
  ///
  /// In tr, this message translates to:
  /// **'Gelir Türü'**
  String get onboardingFinanceStep1Title;

  /// No description provided for @onboardingFinanceStep1Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birincil gelirini nasıl elde ediyorsun?'**
  String get onboardingFinanceStep1Subtitle;

  /// No description provided for @onboardingFinanceIncomeSalary.
  ///
  /// In tr, this message translates to:
  /// **'Maaş'**
  String get onboardingFinanceIncomeSalary;

  /// No description provided for @onboardingFinanceIncomeSelfEmployed.
  ///
  /// In tr, this message translates to:
  /// **'Serbest Çalışan'**
  String get onboardingFinanceIncomeSelfEmployed;

  /// No description provided for @onboardingFinanceIncomeMixed.
  ///
  /// In tr, this message translates to:
  /// **'Karma'**
  String get onboardingFinanceIncomeMixed;

  /// No description provided for @onboardingFinancePayFreqLabel.
  ///
  /// In tr, this message translates to:
  /// **'ÖDEME SIKLIĞI'**
  String get onboardingFinancePayFreqLabel;

  /// No description provided for @onboardingFinancePayWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get onboardingFinancePayWeekly;

  /// No description provided for @onboardingFinancePayBiweekly.
  ///
  /// In tr, this message translates to:
  /// **'İki Haftalık'**
  String get onboardingFinancePayBiweekly;

  /// No description provided for @onboardingFinancePayMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get onboardingFinancePayMonthly;

  /// No description provided for @onboardingFinanceStep2Title.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Rakamlar'**
  String get onboardingFinanceStep2Title;

  /// No description provided for @onboardingFinanceStep2Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşık aylık tutarlarını gir.'**
  String get onboardingFinanceStep2Subtitle;

  /// No description provided for @onboardingFinanceFieldMonthlyIncome.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Gelir'**
  String get onboardingFinanceFieldMonthlyIncome;

  /// No description provided for @onboardingFinanceFieldMonthlyFixedExpense.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Sabit Giderler'**
  String get onboardingFinanceFieldMonthlyFixedExpense;

  /// No description provided for @onboardingFinanceDailyNetBudget.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Net Bütçe'**
  String get onboardingFinanceDailyNetBudget;

  /// No description provided for @onboardingFinanceStep3Title.
  ///
  /// In tr, this message translates to:
  /// **'Yükümlülükler'**
  String get onboardingFinanceStep3Title;

  /// No description provided for @onboardingFinanceStep3Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktif borcun veya süregelen yükümlülüğün var mı?'**
  String get onboardingFinanceStep3Subtitle;

  /// No description provided for @onboardingFinanceDebtNo.
  ///
  /// In tr, this message translates to:
  /// **'Borç Yok'**
  String get onboardingFinanceDebtNo;

  /// No description provided for @onboardingFinanceDebtYes.
  ///
  /// In tr, this message translates to:
  /// **'Borç Var'**
  String get onboardingFinanceDebtYes;

  /// No description provided for @onboardingFinanceObligationLabel.
  ///
  /// In tr, this message translates to:
  /// **'YÜKÜMLÜLÜK SEVİYESİ'**
  String get onboardingFinanceObligationLabel;

  /// No description provided for @onboardingFinanceLevelLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get onboardingFinanceLevelLow;

  /// No description provided for @onboardingFinanceLevelMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get onboardingFinanceLevelMedium;

  /// No description provided for @onboardingFinanceLevelHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get onboardingFinanceLevelHigh;

  /// No description provided for @onboardingFinanceStep4Title.
  ///
  /// In tr, this message translates to:
  /// **'Risk Profili'**
  String get onboardingFinanceStep4Title;

  /// No description provided for @onboardingFinanceStep4Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yatırım riskine ne kadar rahat yaklaşıyorsun?'**
  String get onboardingFinanceStep4Subtitle;

  /// No description provided for @onboardingFinanceRiskConservative.
  ///
  /// In tr, this message translates to:
  /// **'Korumacı'**
  String get onboardingFinanceRiskConservative;

  /// No description provided for @onboardingFinanceRiskBalanced.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli'**
  String get onboardingFinanceRiskBalanced;

  /// No description provided for @onboardingFinanceRiskAggressive.
  ///
  /// In tr, this message translates to:
  /// **'Agresif'**
  String get onboardingFinanceRiskAggressive;

  /// No description provided for @onboardingFinanceHorizonLabel.
  ///
  /// In tr, this message translates to:
  /// **'YATIRIM VADESİ'**
  String get onboardingFinanceHorizonLabel;

  /// No description provided for @onboardingFinanceHorizonShort.
  ///
  /// In tr, this message translates to:
  /// **'Kısa (< 2 yıl)'**
  String get onboardingFinanceHorizonShort;

  /// No description provided for @onboardingFinanceHorizonMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta (2-5 yıl)'**
  String get onboardingFinanceHorizonMedium;

  /// No description provided for @onboardingFinanceHorizonLong.
  ///
  /// In tr, this message translates to:
  /// **'Uzun (5+ yıl)'**
  String get onboardingFinanceHorizonLong;

  /// No description provided for @onboardingFinanceStep5Title.
  ///
  /// In tr, this message translates to:
  /// **'Portföy'**
  String get onboardingFinanceStep5Title;

  /// No description provided for @onboardingFinanceStep5Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'İstersen mevcut varlıklarını ekle. Bu adımı atlayabilirsin.'**
  String get onboardingFinanceStep5Subtitle;

  /// No description provided for @onboardingFinanceAddAsset.
  ///
  /// In tr, this message translates to:
  /// **'Varlık Ekle'**
  String get onboardingFinanceAddAsset;

  /// No description provided for @onboardingFinanceStep6Title.
  ///
  /// In tr, this message translates to:
  /// **'Tasarruf Hedefleri'**
  String get onboardingFinanceStep6Title;

  /// No description provided for @onboardingFinanceStep6Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Finansal hedeflerini belirle.'**
  String get onboardingFinanceStep6Subtitle;

  /// No description provided for @onboardingFinanceSavingsRate.
  ///
  /// In tr, this message translates to:
  /// **'Tasarruf Oranı'**
  String get onboardingFinanceSavingsRate;

  /// No description provided for @onboardingFinanceEmergencyFund.
  ///
  /// In tr, this message translates to:
  /// **'Acil Durum Fonu'**
  String get onboardingFinanceEmergencyFund;

  /// No description provided for @onboardingFinanceMonthlySavings.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Tasarruf'**
  String get onboardingFinanceMonthlySavings;

  /// No description provided for @onboardingFinanceEmergencyFundTarget.
  ///
  /// In tr, this message translates to:
  /// **'Acil Durum Fonu Hedefi'**
  String get onboardingFinanceEmergencyFundTarget;

  /// No description provided for @onboardingFinanceStep7Title.
  ///
  /// In tr, this message translates to:
  /// **'Gözden Geçir & Oluştur'**
  String get onboardingFinanceStep7Title;

  /// No description provided for @onboardingFinanceStep7Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Finans ortamın hazır.'**
  String get onboardingFinanceStep7Subtitle;

  /// No description provided for @onboardingFinanceSubmitButton.
  ///
  /// In tr, this message translates to:
  /// **'Kurulumu Bitir'**
  String get onboardingFinanceSubmitButton;

  /// No description provided for @onboardingFinanceSummaryIncomeType.
  ///
  /// In tr, this message translates to:
  /// **'Gelir Türü'**
  String get onboardingFinanceSummaryIncomeType;

  /// No description provided for @onboardingFinanceSummaryPayFreq.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme Sıklığı'**
  String get onboardingFinanceSummaryPayFreq;

  /// No description provided for @onboardingFinanceSummaryFixedExpense.
  ///
  /// In tr, this message translates to:
  /// **'Sabit Giderler'**
  String get onboardingFinanceSummaryFixedExpense;

  /// No description provided for @onboardingFinanceSummaryRiskProfile.
  ///
  /// In tr, this message translates to:
  /// **'Risk Profili'**
  String get onboardingFinanceSummaryRiskProfile;

  /// No description provided for @onboardingFinanceSummaryHorizon.
  ///
  /// In tr, this message translates to:
  /// **'Vade'**
  String get onboardingFinanceSummaryHorizon;

  /// No description provided for @onboardingFinanceSummaryAssets.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklar'**
  String get onboardingFinanceSummaryAssets;

  /// No description provided for @onboardingFinanceSummaryTargetSavings.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Tasarruf'**
  String get onboardingFinanceSummaryTargetSavings;

  /// No description provided for @onboardingFinanceAddAssetDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Varlık Ekle'**
  String get onboardingFinanceAddAssetDialogTitle;

  /// No description provided for @onboardingFinanceAssetFieldType.
  ///
  /// In tr, this message translates to:
  /// **'Tür'**
  String get onboardingFinanceAssetFieldType;

  /// No description provided for @onboardingFinanceAssetFieldName.
  ///
  /// In tr, this message translates to:
  /// **'Ad (opsiyonel)'**
  String get onboardingFinanceAssetFieldName;

  /// No description provided for @onboardingFinanceDialogCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get onboardingFinanceDialogCancel;

  /// No description provided for @onboardingFinanceDialogAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get onboardingFinanceDialogAdd;

  /// No description provided for @routinesTopBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rutinlerim'**
  String get routinesTopBarTitle;

  /// No description provided for @routinesNewFab.
  ///
  /// In tr, this message translates to:
  /// **'Yeni rutin'**
  String get routinesNewFab;

  /// No description provided for @routinesModuleAll.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi'**
  String get routinesModuleAll;

  /// No description provided for @routinesModuleHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get routinesModuleHealth;

  /// No description provided for @routinesModuleLife.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam'**
  String get routinesModuleLife;

  /// No description provided for @routinesModuleEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get routinesModuleEducation;

  /// No description provided for @routinesModuleFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get routinesModuleFinance;

  /// No description provided for @routinesActiveHeading.
  ///
  /// In tr, this message translates to:
  /// **'Aktif rutinler'**
  String get routinesActiveHeading;

  /// No description provided for @routinesSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Rutin ara…'**
  String get routinesSearchHint;

  /// No description provided for @routinesNoFilterMatch.
  ///
  /// In tr, this message translates to:
  /// **'Filtrelere uyan rutin yok'**
  String get routinesNoFilterMatch;

  /// No description provided for @routinesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz rutinin yok'**
  String get routinesEmptyTitle;

  /// No description provided for @routinesEmptySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Şablon kütüphanesinden seç ya da sıfırdan kendine özel rutin yarat.'**
  String get routinesEmptySubtitle;

  /// No description provided for @routinesBrowseTemplates.
  ///
  /// In tr, this message translates to:
  /// **'Şablonlara göz at'**
  String get routinesBrowseTemplates;

  /// No description provided for @routinesDeleteDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rutini sil?'**
  String get routinesDeleteDialogTitle;

  /// No description provided for @routinesCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get routinesCancel;

  /// No description provided for @routinesDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get routinesDelete;

  /// No description provided for @routinesGentleStreakTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Nazik streak: 1 atlama serbest'**
  String get routinesGentleStreakTooltip;

  /// No description provided for @routinesCompleteTodayTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bugün tamamla'**
  String get routinesCompleteTodayTooltip;

  /// No description provided for @routinesDetailTopBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rutin'**
  String get routinesDetailTopBarTitle;

  /// No description provided for @routinesPillCritical.
  ///
  /// In tr, this message translates to:
  /// **'Kritik'**
  String get routinesPillCritical;

  /// No description provided for @routinesPillGentleStreak.
  ///
  /// In tr, this message translates to:
  /// **'Nazik streak'**
  String get routinesPillGentleStreak;

  /// No description provided for @routinesPillStrictStreak.
  ///
  /// In tr, this message translates to:
  /// **'Sıkı streak'**
  String get routinesPillStrictStreak;

  /// No description provided for @routinesHeatmapSectionLabel.
  ///
  /// In tr, this message translates to:
  /// **'SON 12 HAFTA'**
  String get routinesHeatmapSectionLabel;

  /// No description provided for @routinesConsistencySectionLabel.
  ///
  /// In tr, this message translates to:
  /// **'TUTARLILIK · 7 GÜNLÜK ORTALAMA'**
  String get routinesConsistencySectionLabel;

  /// No description provided for @routinesEditButton.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get routinesEditButton;

  /// No description provided for @routinesCompleteTodayButton.
  ///
  /// In tr, this message translates to:
  /// **'Bugün tamamla'**
  String get routinesCompleteTodayButton;

  /// No description provided for @routinesDeleteRoutineButton.
  ///
  /// In tr, this message translates to:
  /// **'Rutini sil'**
  String get routinesDeleteRoutineButton;

  /// No description provided for @routinesTemplateSourceLabel.
  ///
  /// In tr, this message translates to:
  /// **'ŞABLON KAYNAĞI'**
  String get routinesTemplateSourceLabel;

  /// No description provided for @routinesIdentityLabel.
  ///
  /// In tr, this message translates to:
  /// **'KİMLİK · NEDEN'**
  String get routinesIdentityLabel;

  /// No description provided for @routinesNotesLabel.
  ///
  /// In tr, this message translates to:
  /// **'NOTLAR'**
  String get routinesNotesLabel;

  /// No description provided for @routinesConsistencyChartEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç gün tamamladıkça tutarlılık eğrin burada belirir.'**
  String get routinesConsistencyChartEmpty;

  /// No description provided for @routinesBuilderEditTopBar.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get routinesBuilderEditTopBar;

  /// No description provided for @routinesBuilderNewTopBar.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Rutin'**
  String get routinesBuilderNewTopBar;

  /// No description provided for @routinesBuilderEditHeading.
  ///
  /// In tr, this message translates to:
  /// **'Rutini düzenle'**
  String get routinesBuilderEditHeading;

  /// No description provided for @routinesBuilderNewHeading.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırdan rutin'**
  String get routinesBuilderNewHeading;

  /// No description provided for @routinesBuilderEditSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu rutinin alanlarını güncelle. Geçmiş tamamlamalar korunur.'**
  String get routinesBuilderEditSubtitle;

  /// No description provided for @routinesBuilderNewSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir şablon yerine kendi yapındakini ekle. Her şey tek ekranda.'**
  String get routinesBuilderNewSubtitle;

  /// No description provided for @routinesBuilderNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Adı'**
  String get routinesBuilderNameLabel;

  /// No description provided for @routinesBuilderNameHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. Sabah 10 dk meditasyon'**
  String get routinesBuilderNameHint;

  /// No description provided for @routinesBuilderIdentityLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kimlik · Neden (opsiyonel)'**
  String get routinesBuilderIdentityLabel;

  /// No description provided for @routinesBuilderIdentityHelp.
  ///
  /// In tr, this message translates to:
  /// **'Bu rutin seni kim yapıyor? Kimlik temelli alışkanlıklar daha kalıcıdır.'**
  String get routinesBuilderIdentityHelp;

  /// No description provided for @routinesBuilderIdentityHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. Sağlıklı ve disiplinli biri olmak istiyorum'**
  String get routinesBuilderIdentityHint;

  /// No description provided for @routinesBuilderTrackTypeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl izlersin?'**
  String get routinesBuilderTrackTypeLabel;

  /// No description provided for @routinesKindCheckbox.
  ///
  /// In tr, this message translates to:
  /// **'Tik'**
  String get routinesKindCheckbox;

  /// No description provided for @routinesKindQuantity.
  ///
  /// In tr, this message translates to:
  /// **'Sayı'**
  String get routinesKindQuantity;

  /// No description provided for @routinesKindDuration.
  ///
  /// In tr, this message translates to:
  /// **'Süre (dk)'**
  String get routinesKindDuration;

  /// No description provided for @routinesKindTargetByDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarihli'**
  String get routinesKindTargetByDate;

  /// No description provided for @routinesKindAvoid.
  ///
  /// In tr, this message translates to:
  /// **'Bırakma'**
  String get routinesKindAvoid;

  /// No description provided for @routinesHealthSourceSteps.
  ///
  /// In tr, this message translates to:
  /// **'Adım'**
  String get routinesHealthSourceSteps;

  /// No description provided for @routinesHealthSourceSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get routinesHealthSourceSleep;

  /// No description provided for @routinesHealthSourceWorkout.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman'**
  String get routinesHealthSourceWorkout;

  /// No description provided for @routinesModuleLifeChip.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam'**
  String get routinesModuleLifeChip;

  /// No description provided for @routinesWeekdayMon.
  ///
  /// In tr, this message translates to:
  /// **'Pzt'**
  String get routinesWeekdayMon;

  /// No description provided for @routinesWeekdayTue.
  ///
  /// In tr, this message translates to:
  /// **'Sal'**
  String get routinesWeekdayTue;

  /// No description provided for @routinesWeekdayWed.
  ///
  /// In tr, this message translates to:
  /// **'Çar'**
  String get routinesWeekdayWed;

  /// No description provided for @routinesWeekdayThu.
  ///
  /// In tr, this message translates to:
  /// **'Per'**
  String get routinesWeekdayThu;

  /// No description provided for @routinesWeekdayFri.
  ///
  /// In tr, this message translates to:
  /// **'Cum'**
  String get routinesWeekdayFri;

  /// No description provided for @routinesWeekdaySat.
  ///
  /// In tr, this message translates to:
  /// **'Cmt'**
  String get routinesWeekdaySat;

  /// No description provided for @routinesWeekdaySun.
  ///
  /// In tr, this message translates to:
  /// **'Paz'**
  String get routinesWeekdaySun;

  /// No description provided for @routinesBuilderNotFoundSnack.
  ///
  /// In tr, this message translates to:
  /// **'Rutin bulunamadı'**
  String get routinesBuilderNotFoundSnack;

  /// No description provided for @routinesBuilderNameRequiredSnack.
  ///
  /// In tr, this message translates to:
  /// **'Rutinin bir adı olmalı'**
  String get routinesBuilderNameRequiredSnack;

  /// No description provided for @routinesBuilderPickDaySnack.
  ///
  /// In tr, this message translates to:
  /// **'En az bir gün seç'**
  String get routinesBuilderPickDaySnack;

  /// No description provided for @routinesAvoidExplainer.
  ///
  /// In tr, this message translates to:
  /// **'Bırakma rutini: yapmak istemediğin bir şeyden kaçınırsın (alkol, ekran, sigara…). Temiz geçen her günü işaretle — serin \"temiz gün\" sayar.'**
  String get routinesAvoidExplainer;

  /// No description provided for @routinesTargetHint3.
  ///
  /// In tr, this message translates to:
  /// **'Hedef (örn. 3)'**
  String get routinesTargetHint3;

  /// No description provided for @routinesUnitHintGlass.
  ///
  /// In tr, this message translates to:
  /// **'Birim (örn. bardak)'**
  String get routinesUnitHintGlass;

  /// No description provided for @routinesDurationHint20.
  ///
  /// In tr, this message translates to:
  /// **'Süre dakika (örn. 20)'**
  String get routinesDurationHint20;

  /// No description provided for @routinesTargetHint5.
  ///
  /// In tr, this message translates to:
  /// **'Hedef (örn. 5)'**
  String get routinesTargetHint5;

  /// No description provided for @routinesUnitHintKg.
  ///
  /// In tr, this message translates to:
  /// **'Birim (örn. kg)'**
  String get routinesUnitHintKg;

  /// No description provided for @routinesPickEndDate.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş tarihi seç'**
  String get routinesPickEndDate;

  /// No description provided for @routinesHealthAutoLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlıktan otomatik tamamla (opsiyonel)'**
  String get routinesHealthAutoLabel;

  /// No description provided for @routinesHealthStepsExplainer.
  ///
  /// In tr, this message translates to:
  /// **'Apple Health / Health Connect günlük adımın 7.000\'i geçince bu rutini otomatik işaretler. İzin cihazda istenir.'**
  String get routinesHealthStepsExplainer;

  /// No description provided for @routinesHealthSleepExplainer.
  ///
  /// In tr, this message translates to:
  /// **'Gece uykun 6 saati (360 dk) geçince bu rutin otomatik tamamlanır. İzin cihazda istenir.'**
  String get routinesHealthSleepExplainer;

  /// No description provided for @routinesHealthWorkoutExplainer.
  ///
  /// In tr, this message translates to:
  /// **'O gün kayıtlı bir antrenman olduğunda bu rutin otomatik tamamlanır. İzin cihazda istenir.'**
  String get routinesHealthWorkoutExplainer;

  /// No description provided for @routinesAreaLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hangi alan?'**
  String get routinesAreaLabel;

  /// No description provided for @routinesFrequencyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sıklık'**
  String get routinesFrequencyLabel;

  /// No description provided for @routinesFreqDailySegment.
  ///
  /// In tr, this message translates to:
  /// **'Her gün'**
  String get routinesFreqDailySegment;

  /// No description provided for @routinesFreqSpecificDaysSegment.
  ///
  /// In tr, this message translates to:
  /// **'Belirli günler'**
  String get routinesFreqSpecificDaysSegment;

  /// No description provided for @routinesDescriptionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (opsiyonel)'**
  String get routinesDescriptionLabel;

  /// No description provided for @routinesDescriptionHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. Her gün uyanır uyanmaz'**
  String get routinesDescriptionHint;

  /// No description provided for @routinesReminderLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma'**
  String get routinesReminderLabel;

  /// No description provided for @routinesReminderNone.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma yok (ekle)'**
  String get routinesReminderNone;

  /// No description provided for @routinesReminderComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim sistemi sonraki güncellemeyle gelecek; şimdilik kayıtlı kalır.'**
  String get routinesReminderComingSoon;

  /// No description provided for @routinesCriticalLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kritik rutin'**
  String get routinesCriticalLabel;

  /// No description provided for @routinesCriticalSub.
  ///
  /// In tr, this message translates to:
  /// **'Bu rutini atlamak güne \"yarıda\" puanı verir'**
  String get routinesCriticalSub;

  /// No description provided for @routinesGentleStreakLabel.
  ///
  /// In tr, this message translates to:
  /// **'Nazik streak'**
  String get routinesGentleStreakLabel;

  /// No description provided for @routinesGentleStreakSub.
  ///
  /// In tr, this message translates to:
  /// **'Açık: 1 atlama serbest. Kapalı: sıkı, tek miss streak sıfırlar.'**
  String get routinesGentleStreakSub;

  /// No description provided for @routinesSaveChangesButton.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikleri Kaydet'**
  String get routinesSaveChangesButton;

  /// No description provided for @routinesSaveRoutineButton.
  ///
  /// In tr, this message translates to:
  /// **'Rutini Kaydet'**
  String get routinesSaveRoutineButton;

  /// No description provided for @routinesNotifTrackerComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim ve tracker bağlantısı sonraki güncellemede gelecek.'**
  String get routinesNotifTrackerComingSoon;

  /// No description provided for @routinesInsightsTopBar.
  ///
  /// In tr, this message translates to:
  /// **'İçgörüler'**
  String get routinesInsightsTopBar;

  /// No description provided for @routinesInsightsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz rutin yok. Birkaç rutin ekleyip tamamladıkça içgörülerin burada belirir.'**
  String get routinesInsightsEmpty;

  /// No description provided for @routinesInsightsHeading.
  ///
  /// In tr, this message translates to:
  /// **'Rutin İçgörüleri'**
  String get routinesInsightsHeading;

  /// No description provided for @routinesStatActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif rutin'**
  String get routinesStatActive;

  /// No description provided for @routinesStatTotalCompletions.
  ///
  /// In tr, this message translates to:
  /// **'Toplam tamamlama'**
  String get routinesStatTotalCompletions;

  /// No description provided for @routinesStatLast30.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 gün'**
  String get routinesStatLast30;

  /// No description provided for @routinesStatConsistency.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlılık'**
  String get routinesStatConsistency;

  /// No description provided for @routinesInsightMostConsistent.
  ///
  /// In tr, this message translates to:
  /// **'En istikrarlı'**
  String get routinesInsightMostConsistent;

  /// No description provided for @routinesInsightStrongestWeekday.
  ///
  /// In tr, this message translates to:
  /// **'En güçlü günün'**
  String get routinesInsightStrongestWeekday;

  /// No description provided for @routinesModuleBreakdownLabel.
  ///
  /// In tr, this message translates to:
  /// **'MODÜL DAĞILIMI'**
  String get routinesModuleBreakdownLabel;

  /// No description provided for @routinesHealthSectionLabel.
  ///
  /// In tr, this message translates to:
  /// **'SAĞLIK'**
  String get routinesHealthSectionLabel;

  /// No description provided for @routinesHealthSyncDescription.
  ///
  /// In tr, this message translates to:
  /// **'Apple Health / Health Connect\'ten adım, uyku ve antrenman verisini okuyup eşleşen rutinleri otomatik tamamlar. İzin cihazda istenir.'**
  String get routinesHealthSyncDescription;

  /// No description provided for @routinesHealthSyncFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık verisi okunamadı — cihazda izin gerekli.'**
  String get routinesHealthSyncFailed;

  /// No description provided for @routinesHealthSyncNoMatch.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanacak eşleşen sağlık verisi bulunamadı.'**
  String get routinesHealthSyncNoMatch;

  /// No description provided for @routinesHealthSyncBusy.
  ///
  /// In tr, this message translates to:
  /// **'Eşitleniyor…'**
  String get routinesHealthSyncBusy;

  /// No description provided for @routinesHealthSyncButton.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık verisiyle eşitle'**
  String get routinesHealthSyncButton;

  /// No description provided for @routinesValueCheckInEnterValue.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü değeri gir'**
  String get routinesValueCheckInEnterValue;

  /// No description provided for @routinesValueCheckInValueHint.
  ///
  /// In tr, this message translates to:
  /// **'Değer'**
  String get routinesValueCheckInValueHint;

  /// No description provided for @routinesValueCheckInNoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Not (opsiyonel)'**
  String get routinesValueCheckInNoteHint;

  /// No description provided for @routinesValueCheckInInvalidNumber.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir sayı gir'**
  String get routinesValueCheckInInvalidNumber;

  /// No description provided for @routinesValueCheckInCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get routinesValueCheckInCancel;

  /// No description provided for @routinesSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get routinesSaveButton;

  /// No description provided for @routinesTodaySectionLabel.
  ///
  /// In tr, this message translates to:
  /// **'RUTİNLERİM'**
  String get routinesTodaySectionLabel;

  /// No description provided for @routinesTodaySeeAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü gör'**
  String get routinesTodaySeeAll;

  /// No description provided for @routinesTodayEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz rutinin yok'**
  String get routinesTodayEmptyTitle;

  /// No description provided for @routinesTodayEmptySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Şablon kütüphanesinden seç ya da kendi rutinini oluştur'**
  String get routinesTodayEmptySubtitle;

  /// No description provided for @routinesTodayGentleStreakTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Nazik streak'**
  String get routinesTodayGentleStreakTooltip;

  /// No description provided for @routinesTodayCompleteTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Tamamla'**
  String get routinesTodayCompleteTooltip;

  /// No description provided for @routinesMonthJan.
  ///
  /// In tr, this message translates to:
  /// **'Oca'**
  String get routinesMonthJan;

  /// No description provided for @routinesMonthFeb.
  ///
  /// In tr, this message translates to:
  /// **'Şub'**
  String get routinesMonthFeb;

  /// No description provided for @routinesMonthMar.
  ///
  /// In tr, this message translates to:
  /// **'Mar'**
  String get routinesMonthMar;

  /// No description provided for @routinesMonthApr.
  ///
  /// In tr, this message translates to:
  /// **'Nis'**
  String get routinesMonthApr;

  /// No description provided for @routinesMonthMay.
  ///
  /// In tr, this message translates to:
  /// **'May'**
  String get routinesMonthMay;

  /// No description provided for @routinesMonthJun.
  ///
  /// In tr, this message translates to:
  /// **'Haz'**
  String get routinesMonthJun;

  /// No description provided for @routinesMonthJul.
  ///
  /// In tr, this message translates to:
  /// **'Tem'**
  String get routinesMonthJul;

  /// No description provided for @routinesMonthAug.
  ///
  /// In tr, this message translates to:
  /// **'Ağu'**
  String get routinesMonthAug;

  /// No description provided for @routinesMonthSep.
  ///
  /// In tr, this message translates to:
  /// **'Eyl'**
  String get routinesMonthSep;

  /// No description provided for @routinesMonthOct.
  ///
  /// In tr, this message translates to:
  /// **'Eki'**
  String get routinesMonthOct;

  /// No description provided for @routinesMonthNov.
  ///
  /// In tr, this message translates to:
  /// **'Kas'**
  String get routinesMonthNov;

  /// No description provided for @routinesMonthDec.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get routinesMonthDec;

  /// No description provided for @settingsTopBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTopBarTitle;

  /// No description provided for @settingsHeroTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ben.'**
  String get settingsHeroTitle;

  /// No description provided for @settingsSectionProfile.
  ///
  /// In tr, this message translates to:
  /// **'PROFİL'**
  String get settingsSectionProfile;

  /// No description provided for @settingsRowIdentityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kimliğin'**
  String get settingsRowIdentityTitle;

  /// No description provided for @settingsRowIdentitySub.
  ///
  /// In tr, this message translates to:
  /// **'Biyometriler, hedef, sleep window'**
  String get settingsRowIdentitySub;

  /// No description provided for @settingsRowMentorPersonaTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mentor Persona'**
  String get settingsRowMentorPersonaTitle;

  /// No description provided for @settingsRowMentorPersonaSub.
  ///
  /// In tr, this message translates to:
  /// **'AI koçluk tonunu seç'**
  String get settingsRowMentorPersonaSub;

  /// No description provided for @settingsRowAiMemoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'AI Hafıza'**
  String get settingsRowAiMemoryTitle;

  /// No description provided for @settingsRowAiMemorySub.
  ///
  /// In tr, this message translates to:
  /// **'AI\'ın senin hakkında hatırladığı gerçekler'**
  String get settingsRowAiMemorySub;

  /// No description provided for @settingsRowRoutinesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rutinlerim'**
  String get settingsRowRoutinesTitle;

  /// No description provided for @settingsRowRoutinesSub.
  ///
  /// In tr, this message translates to:
  /// **'Aktif rutinleri gör, tamamla, düzenle'**
  String get settingsRowRoutinesSub;

  /// No description provided for @settingsRowInsightsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İçgörüler'**
  String get settingsRowInsightsTitle;

  /// No description provided for @settingsRowInsightsSub.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlılık, en istikrarlı rutin, modül dağılımı'**
  String get settingsRowInsightsSub;

  /// No description provided for @settingsRowBrainSetupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beyin Kurulumu'**
  String get settingsRowBrainSetupTitle;

  /// No description provided for @settingsRowBrainSetupSub.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık profili + şu-anki/hayalimdeki ben + hedeflerle beyni tohumla'**
  String get settingsRowBrainSetupSub;

  /// No description provided for @settingsRowBrainInsightsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beyin İçgörüleri'**
  String get settingsRowBrainInsightsTitle;

  /// No description provided for @settingsRowBrainInsightsSub.
  ///
  /// In tr, this message translates to:
  /// **'Alanlar-arası örüntüler + beyne kişisel soru sor'**
  String get settingsRowBrainInsightsSub;

  /// No description provided for @settingsRowZReportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Z-Rapor (Günlük)'**
  String get settingsRowZReportTitle;

  /// No description provided for @settingsRowZReportSub.
  ///
  /// In tr, this message translates to:
  /// **'Akşam sesli/yazılı raporla günü beyne işle'**
  String get settingsRowZReportSub;

  /// No description provided for @settingsRowBrainSettingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beyin Ayarları'**
  String get settingsRowBrainSettingsTitle;

  /// No description provided for @settingsRowBrainSettingsSub.
  ///
  /// In tr, this message translates to:
  /// **'Model durumu + indirme + gizlilik + beyni sıfırla'**
  String get settingsRowBrainSettingsSub;

  /// No description provided for @settingsRowProgramsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Programlar'**
  String get settingsRowProgramsTitle;

  /// No description provided for @settingsRowProgramsSub.
  ///
  /// In tr, this message translates to:
  /// **'Çok günlük programlar — 21 gün sabah reset, vb.'**
  String get settingsRowProgramsSub;

  /// No description provided for @settingsRowHouseholdTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hane'**
  String get settingsRowHouseholdTitle;

  /// No description provided for @settingsRowHouseholdSub.
  ///
  /// In tr, this message translates to:
  /// **'Aile / eşle veri paylaşımı'**
  String get settingsRowHouseholdSub;

  /// No description provided for @settingsSectionFinance.
  ///
  /// In tr, this message translates to:
  /// **'FİNANS'**
  String get settingsSectionFinance;

  /// No description provided for @settingsRowCategoryRulesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik kategori kuralları'**
  String get settingsRowCategoryRulesTitle;

  /// No description provided for @settingsRowCategoryRulesSub.
  ///
  /// In tr, this message translates to:
  /// **'Merchant → kategori atama'**
  String get settingsRowCategoryRulesSub;

  /// No description provided for @settingsRowSubscriptionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Abonelikler'**
  String get settingsRowSubscriptionsTitle;

  /// No description provided for @settingsRowSubscriptionsSub.
  ///
  /// In tr, this message translates to:
  /// **'Aktif + kullanılmayan abonelik takibi'**
  String get settingsRowSubscriptionsSub;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In tr, this message translates to:
  /// **'HESAP'**
  String get settingsSectionAccount;

  /// No description provided for @settingsRowSignInTitle.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap / Kayıt ol'**
  String get settingsRowSignInTitle;

  /// No description provided for @settingsRowSignInSub.
  ///
  /// In tr, this message translates to:
  /// **'Bulut senkronizasyonu için'**
  String get settingsRowSignInSub;

  /// No description provided for @settingsRowSignOutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oturumu kapat'**
  String get settingsRowSignOutTitle;

  /// No description provided for @settingsRowSignOutSub.
  ///
  /// In tr, this message translates to:
  /// **'Bulut senkronizasyonu bu cihazda durur'**
  String get settingsRowSignOutSub;

  /// No description provided for @settingsSignOutDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oturum kapatılsın mı?'**
  String get settingsSignOutDialogTitle;

  /// No description provided for @settingsSignOutDialogBody.
  ///
  /// In tr, this message translates to:
  /// **'Yerel verilerin bu cihazda kalır. Tekrar giriş yapana kadar bulut senkronizasyonu durur.'**
  String get settingsSignOutDialogBody;

  /// No description provided for @settingsSignedOutSnack.
  ///
  /// In tr, this message translates to:
  /// **'Oturum kapatıldı.'**
  String get settingsSignedOutSnack;

  /// No description provided for @settingsSignOutFailedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Oturum kapatılamadı: {error}'**
  String settingsSignOutFailedSnack(Object error);

  /// No description provided for @settingsRowPlansTitle.
  ///
  /// In tr, this message translates to:
  /// **'Planlar / Yükselt'**
  String get settingsRowPlansTitle;

  /// No description provided for @settingsRowPlansSub.
  ///
  /// In tr, this message translates to:
  /// **'Free / Orta / Tam — 1 ay ücretsiz deneme'**
  String get settingsRowPlansSub;

  /// No description provided for @settingsSectionData.
  ///
  /// In tr, this message translates to:
  /// **'VERİ'**
  String get settingsSectionData;

  /// No description provided for @settingsRowCategoriesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler'**
  String get settingsRowCategoriesTitle;

  /// No description provided for @settingsRowCategoriesSub.
  ///
  /// In tr, this message translates to:
  /// **'Aktif + arşivli takip kategorileri'**
  String get settingsRowCategoriesSub;

  /// No description provided for @settingsRowTemplateLibraryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şablon kütüphanesi'**
  String get settingsRowTemplateLibraryTitle;

  /// No description provided for @settingsRowTemplateLibrarySub.
  ///
  /// In tr, this message translates to:
  /// **'60+ hazır plan · antrenman, beslenme, finans, alışkanlık'**
  String get settingsRowTemplateLibrarySub;

  /// No description provided for @settingsRowSyncNowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi senkronize et'**
  String get settingsRowSyncNowTitle;

  /// No description provided for @settingsRowSyncNowSub.
  ///
  /// In tr, this message translates to:
  /// **'Bulutla manuel sync'**
  String get settingsRowSyncNowSub;

  /// No description provided for @settingsSyncStartedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyon başlatıldı.'**
  String get settingsSyncStartedSnack;

  /// No description provided for @settingsRowExportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktar'**
  String get settingsRowExportTitle;

  /// No description provided for @settingsRowExportSub.
  ///
  /// In tr, this message translates to:
  /// **'JSON / CSV indirme'**
  String get settingsRowExportSub;

  /// No description provided for @settingsRowDoctorReportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Doktor raporu (PDF)'**
  String get settingsRowDoctorReportTitle;

  /// No description provided for @settingsRowDoctorReportSub.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık verinin temiz bir özetini paylaş'**
  String get settingsRowDoctorReportSub;

  /// No description provided for @doctorReportPeriodTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rapor aralığı'**
  String get doctorReportPeriodTitle;

  /// No description provided for @doctorReportPeriod7.
  ///
  /// In tr, this message translates to:
  /// **'Son 7 gün'**
  String get doctorReportPeriod7;

  /// No description provided for @doctorReportPeriod30.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 gün'**
  String get doctorReportPeriod30;

  /// No description provided for @doctorReportPeriod90.
  ///
  /// In tr, this message translates to:
  /// **'Son 90 gün'**
  String get doctorReportPeriod90;

  /// No description provided for @doctorReportNote.
  ///
  /// In tr, this message translates to:
  /// **'PDF, klinisyenlerle kolay paylaşım için İngilizce oluşturulur. Sen paylaşmadıkça hiçbir şey cihazından çıkmaz.'**
  String get doctorReportNote;

  /// No description provided for @doctorReportGenerate.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur ve paylaş'**
  String get doctorReportGenerate;

  /// No description provided for @doctorReportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Rapor oluşturulamadı: {error}'**
  String doctorReportFailed(Object error);

  /// No description provided for @settingsRowBackupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedek'**
  String get settingsRowBackupTitle;

  /// No description provided for @settingsRowBackupSub.
  ///
  /// In tr, this message translates to:
  /// **'iCloud / Google Drive'**
  String get settingsRowBackupSub;

  /// No description provided for @settingsRowArchiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv'**
  String get settingsRowArchiveTitle;

  /// No description provided for @settingsRowArchiveSub.
  ///
  /// In tr, this message translates to:
  /// **'Tüm aylık raporlar'**
  String get settingsRowArchiveSub;

  /// No description provided for @settingsSectionDiagnostics.
  ///
  /// In tr, this message translates to:
  /// **'TANILAMA'**
  String get settingsSectionDiagnostics;

  /// No description provided for @settingsRowDiagnosticsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tanılama'**
  String get settingsRowDiagnosticsTitle;

  /// No description provided for @settingsRowDiagnosticsSub.
  ///
  /// In tr, this message translates to:
  /// **'App health logs, crash reports'**
  String get settingsRowDiagnosticsSub;

  /// No description provided for @settingsRowHealthLogsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık logları'**
  String get settingsRowHealthLogsTitle;

  /// No description provided for @settingsRowHealthLogsSub.
  ///
  /// In tr, this message translates to:
  /// **'Detaylı app health journal'**
  String get settingsRowHealthLogsSub;

  /// No description provided for @settingsRowPrivacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik'**
  String get settingsRowPrivacyTitle;

  /// No description provided for @settingsRowPrivacySub.
  ///
  /// In tr, this message translates to:
  /// **'KVKK & Sentry opt-out'**
  String get settingsRowPrivacySub;

  /// No description provided for @settingsRowPrivacyPolicyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik politikası'**
  String get settingsRowPrivacyPolicyTitle;

  /// No description provided for @settingsRowPrivacyPolicySub.
  ///
  /// In tr, this message translates to:
  /// **'Veri kullanımı, KVKK, GDPR'**
  String get settingsRowPrivacyPolicySub;

  /// No description provided for @settingsRowTermsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım koşulları'**
  String get settingsRowTermsTitle;

  /// No description provided for @settingsRowTermsSub.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet şartları, abonelik kuralları'**
  String get settingsRowTermsSub;

  /// No description provided for @settingsSectionAccountActions.
  ///
  /// In tr, this message translates to:
  /// **'HESAP İŞLEMLERİ'**
  String get settingsSectionAccountActions;

  /// No description provided for @settingsRowDeleteAccountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı kalıcı olarak sil'**
  String get settingsRowDeleteAccountTitle;

  /// No description provided for @settingsRowDeleteAccountSub.
  ///
  /// In tr, this message translates to:
  /// **'Tüm verilerin silinir. Geri alınamaz.'**
  String get settingsRowDeleteAccountSub;

  /// No description provided for @settingsAppFooter.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS v1.5.0 · Offline-first kişisel yaşam işletim sistemi.'**
  String get settingsAppFooter;

  /// No description provided for @settingsDeleteDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı sil'**
  String get settingsDeleteDialogTitle;

  /// No description provided for @settingsDeleteConfirmWord.
  ///
  /// In tr, this message translates to:
  /// **'SİL'**
  String get settingsDeleteConfirmWord;

  /// No description provided for @settingsDeleteDialogIntro.
  ///
  /// In tr, this message translates to:
  /// **'Hesabını silersen şunlar olur:'**
  String get settingsDeleteDialogIntro;

  /// No description provided for @settingsDeleteDialogBulletData.
  ///
  /// In tr, this message translates to:
  /// **'• Tüm verilerin (alışkanlık, hedef, log) silinir.'**
  String get settingsDeleteDialogBulletData;

  /// No description provided for @settingsDeleteDialogBulletSubscription.
  ///
  /// In tr, this message translates to:
  /// **'• Aktif aboneliğin VARSA App Store/Play\'den ayrıca iptal etmen gerekir.'**
  String get settingsDeleteDialogBulletSubscription;

  /// No description provided for @settingsDeleteDialogBulletIrreversible.
  ///
  /// In tr, this message translates to:
  /// **'• Bu işlem geri alınamaz.'**
  String get settingsDeleteDialogBulletIrreversible;

  /// No description provided for @settingsDeleteConfirmPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Onaylamak için aşağıya \"SİL\" yaz:'**
  String get settingsDeleteConfirmPrompt;

  /// No description provided for @settingsCancelButton.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get settingsCancelButton;

  /// No description provided for @settingsDeleteAccountButton.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı sil'**
  String get settingsDeleteAccountButton;

  /// No description provided for @settingsAccountDeletedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın silindi. Çıkış yapılıyor...'**
  String get settingsAccountDeletedSnack;

  /// No description provided for @settingsAccountDeleteFailedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Hesap silinemedi: {error}'**
  String settingsAccountDeleteFailedSnack(Object error);

  /// No description provided for @settingsHouseholdCreateDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hane oluştur'**
  String get settingsHouseholdCreateDialogTitle;

  /// No description provided for @settingsHouseholdCreateDialogHint.
  ///
  /// In tr, this message translates to:
  /// **'Ev'**
  String get settingsHouseholdCreateDialogHint;

  /// No description provided for @settingsHouseholdJoinDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kodla katıl'**
  String get settingsHouseholdJoinDialogTitle;

  /// No description provided for @settingsHouseholdJoinedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Haneye katıldın.'**
  String get settingsHouseholdJoinedSnack;

  /// No description provided for @settingsHouseholdOfflineSnack.
  ///
  /// In tr, this message translates to:
  /// **'Hane paylaşımı için önce bir hesap aç — Ayarlar → Hesap.'**
  String get settingsHouseholdOfflineSnack;

  /// No description provided for @settingsDialogDismissButton.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get settingsDialogDismissButton;

  /// No description provided for @settingsDialogConfirmButton.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get settingsDialogConfirmButton;

  /// No description provided for @settingsHouseholdEmptyHero.
  ///
  /// In tr, this message translates to:
  /// **'Hane.'**
  String get settingsHouseholdEmptyHero;

  /// No description provided for @settingsHouseholdEmptyLabel.
  ///
  /// In tr, this message translates to:
  /// **'HENÜZ HANE YOK'**
  String get settingsHouseholdEmptyLabel;

  /// No description provided for @settingsHouseholdEmptyQuote.
  ///
  /// In tr, this message translates to:
  /// **'\"Bir hane oluştur — eşin, çocuğun, konuğun istediğin alanları seninle paylaşabilir.\"'**
  String get settingsHouseholdEmptyQuote;

  /// No description provided for @settingsHouseholdCreateButton.
  ///
  /// In tr, this message translates to:
  /// **'Hane oluştur'**
  String get settingsHouseholdCreateButton;

  /// No description provided for @settingsHouseholdJoinButton.
  ///
  /// In tr, this message translates to:
  /// **'Kodla katıl'**
  String get settingsHouseholdJoinButton;

  /// No description provided for @settingsHouseholdDetailHero.
  ///
  /// In tr, this message translates to:
  /// **'Hane: {name}.'**
  String settingsHouseholdDetailHero(Object name);

  /// No description provided for @settingsHouseholdMembersShares.
  ///
  /// In tr, this message translates to:
  /// **'{count} ÜYE · 5 PAYLAŞIM'**
  String settingsHouseholdMembersShares(Object count);

  /// No description provided for @settingsHouseholdFooter.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşım gerçek zamanlıdır; bir üyenin yaptığı kayıt herkeste anında görünür. Sahip her zaman tüm verilere erişebilir.'**
  String get settingsHouseholdFooter;

  /// No description provided for @settingsHouseholdSelf.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get settingsHouseholdSelf;

  /// No description provided for @settingsHouseholdRoleOwnerQuoted.
  ///
  /// In tr, this message translates to:
  /// **'\"sahip\"'**
  String get settingsHouseholdRoleOwnerQuoted;

  /// No description provided for @settingsHouseholdMemberSince.
  ///
  /// In tr, this message translates to:
  /// **'üye\n{date}'**
  String settingsHouseholdMemberSince(Object date);

  /// No description provided for @settingsHouseholdRoleQuoted.
  ///
  /// In tr, this message translates to:
  /// **'\"{role}\"'**
  String settingsHouseholdRoleQuoted(Object role);

  /// No description provided for @settingsHouseholdRoleOwner.
  ///
  /// In tr, this message translates to:
  /// **'sahip'**
  String get settingsHouseholdRoleOwner;

  /// No description provided for @settingsHouseholdRolePartner.
  ///
  /// In tr, this message translates to:
  /// **'eş'**
  String get settingsHouseholdRolePartner;

  /// No description provided for @settingsHouseholdRoleGuest.
  ///
  /// In tr, this message translates to:
  /// **'konuk'**
  String get settingsHouseholdRoleGuest;

  /// No description provided for @settingsHouseholdShareLevelFull.
  ///
  /// In tr, this message translates to:
  /// **'tam erişim'**
  String get settingsHouseholdShareLevelFull;

  /// No description provided for @settingsHouseholdShareLevelReadOnly.
  ///
  /// In tr, this message translates to:
  /// **'salt-okunur'**
  String get settingsHouseholdShareLevelReadOnly;

  /// No description provided for @settingsHouseholdShareNotShared.
  ///
  /// In tr, this message translates to:
  /// **'paylaşılmıyor'**
  String get settingsHouseholdShareNotShared;

  /// No description provided for @settingsDomainFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get settingsDomainFinance;

  /// No description provided for @settingsDomainLife.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam'**
  String get settingsDomainLife;

  /// No description provided for @settingsDomainHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get settingsDomainHealth;

  /// No description provided for @settingsDomainVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get settingsDomainVehicle;

  /// No description provided for @settingsDomainCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvim'**
  String get settingsDomainCalendar;

  /// No description provided for @settingsDomainEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get settingsDomainEducation;

  /// No description provided for @settingsHouseholdGenerateInviteLoading.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu üretiliyor…'**
  String get settingsHouseholdGenerateInviteLoading;

  /// No description provided for @settingsHouseholdGenerateInvite.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu üret'**
  String get settingsHouseholdGenerateInvite;

  /// No description provided for @settingsHouseholdInviteHintQuote.
  ///
  /// In tr, this message translates to:
  /// **'\"Kod 72 saat geçerli. Yeni üye yalnızca senin verdiğin izinleri görür.\"'**
  String get settingsHouseholdInviteHintQuote;

  /// No description provided for @settingsHouseholdShareCodeQuote.
  ///
  /// In tr, this message translates to:
  /// **'\"Bu kodu paylaş — bir kişi katılana kadar geçerli.\"'**
  String get settingsHouseholdShareCodeQuote;

  /// No description provided for @settingsHouseholdCodeValid72h.
  ///
  /// In tr, this message translates to:
  /// **'72 saat geçerli'**
  String get settingsHouseholdCodeValid72h;

  /// No description provided for @settingsHouseholdCopyButton.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get settingsHouseholdCopyButton;

  /// No description provided for @settingsHouseholdShareButton.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get settingsHouseholdShareButton;

  /// No description provided for @settingsMemoryHero.
  ///
  /// In tr, this message translates to:
  /// **'AI\'ın hatırladığı.'**
  String get settingsMemoryHero;

  /// No description provided for @settingsMemoryFactsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} GERÇEK KAYITLI'**
  String settingsMemoryFactsCount(Object count);

  /// No description provided for @settingsMemoryComposerHint.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir gerçek ekle...'**
  String get settingsMemoryComposerHint;

  /// No description provided for @settingsMemoryAddPreviewQuote.
  ///
  /// In tr, this message translates to:
  /// **'\"Bunu yaşam kategorisinde, %72 güvenle kaydedeceğim. Sonraki sohbette dikkate alacağım.\"'**
  String get settingsMemoryAddPreviewQuote;

  /// No description provided for @settingsMemoryFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü · {count}'**
  String settingsMemoryFilterAll(Object count);

  /// No description provided for @settingsMemoryFilterHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · {count}'**
  String settingsMemoryFilterHealth(Object count);

  /// No description provided for @settingsMemoryFilterFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans · {count}'**
  String settingsMemoryFilterFinance(Object count);

  /// No description provided for @settingsMemoryFilterEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · {count}'**
  String settingsMemoryFilterEducation(Object count);

  /// No description provided for @settingsMemoryFilterLife.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · {count}'**
  String settingsMemoryFilterLife(Object count);

  /// No description provided for @settingsMemoryFilterVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç · {count}'**
  String settingsMemoryFilterVehicle(Object count);

  /// No description provided for @settingsMemoryFooter.
  ///
  /// In tr, this message translates to:
  /// **'AI bu gerçekleri her yanıt öncesi okur ve sana özel hale getirir.'**
  String get settingsMemoryFooter;

  /// No description provided for @settingsMentorSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get settingsMentorSaveButton;

  /// No description provided for @settingsMentorSectionLabel.
  ///
  /// In tr, this message translates to:
  /// **'MENTOR PERSONA'**
  String get settingsMentorSectionLabel;

  /// No description provided for @settingsMentorIntroQuote.
  ///
  /// In tr, this message translates to:
  /// **'\"Bir tonu seç. AI tüm cevaplarını bu sesle verecek.\"'**
  String get settingsMentorIntroQuote;

  /// No description provided for @settingsMentorPersonaCalmName.
  ///
  /// In tr, this message translates to:
  /// **'Sakin Koç'**
  String get settingsMentorPersonaCalmName;

  /// No description provided for @settingsMentorPersonaToughName.
  ///
  /// In tr, this message translates to:
  /// **'Sert Koç'**
  String get settingsMentorPersonaToughName;

  /// No description provided for @settingsMentorPersonaStoicName.
  ///
  /// In tr, this message translates to:
  /// **'Stoik Bilge'**
  String get settingsMentorPersonaStoicName;

  /// No description provided for @settingsMentorFooter.
  ///
  /// In tr, this message translates to:
  /// **'Persona, AI\'nın günlük cümlelerinde, refleksiyon sorularında ve Z-rapor özetlerinde belirleyici olur. Sohbet sırasında istediğin an değiştirebilirsin.'**
  String get settingsMentorFooter;

  /// No description provided for @settingsProfileAppBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get settingsProfileAppBarTitle;

  /// No description provided for @settingsProfileSectionPersonal.
  ///
  /// In tr, this message translates to:
  /// **'Kisisel Bilgiler'**
  String get settingsProfileSectionPersonal;

  /// No description provided for @settingsProfileFieldFullName.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad'**
  String get settingsProfileFieldFullName;

  /// No description provided for @settingsProfileFieldEmail.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get settingsProfileFieldEmail;

  /// No description provided for @settingsProfileFieldBirthDate.
  ///
  /// In tr, this message translates to:
  /// **'Dogum Tarihi'**
  String get settingsProfileFieldBirthDate;

  /// No description provided for @settingsProfileFieldGender.
  ///
  /// In tr, this message translates to:
  /// **'Cinsiyet'**
  String get settingsProfileFieldGender;

  /// No description provided for @settingsProfileFieldHeight.
  ///
  /// In tr, this message translates to:
  /// **'Boy (cm)'**
  String get settingsProfileFieldHeight;

  /// No description provided for @settingsProfileFieldWeight.
  ///
  /// In tr, this message translates to:
  /// **'Kilo (kg)'**
  String get settingsProfileFieldWeight;

  /// No description provided for @settingsProfileFieldBloodType.
  ///
  /// In tr, this message translates to:
  /// **'Kan Grubu'**
  String get settingsProfileFieldBloodType;

  /// No description provided for @settingsProfileFieldChronicDiseases.
  ///
  /// In tr, this message translates to:
  /// **'Kronik Hastaliklar'**
  String get settingsProfileFieldChronicDiseases;

  /// No description provided for @settingsProfileFieldAllergies.
  ///
  /// In tr, this message translates to:
  /// **'Alerjiler'**
  String get settingsProfileFieldAllergies;

  /// No description provided for @settingsProfileAllergiesHint.
  ///
  /// In tr, this message translates to:
  /// **'Virgul ile ayirin'**
  String get settingsProfileAllergiesHint;

  /// No description provided for @settingsProfileSectionGoals.
  ///
  /// In tr, this message translates to:
  /// **'Hedefler'**
  String get settingsProfileSectionGoals;

  /// No description provided for @settingsProfileGoalDailyCalories.
  ///
  /// In tr, this message translates to:
  /// **'Gunluk Kalori'**
  String get settingsProfileGoalDailyCalories;

  /// No description provided for @settingsProfileGoalDailyWater.
  ///
  /// In tr, this message translates to:
  /// **'Gunluk Su'**
  String get settingsProfileGoalDailyWater;

  /// No description provided for @settingsProfileGoalSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Hedefi'**
  String get settingsProfileGoalSleep;

  /// No description provided for @settingsProfileGoalWeeklyExercise.
  ///
  /// In tr, this message translates to:
  /// **'Haftalik Egzersiz'**
  String get settingsProfileGoalWeeklyExercise;

  /// No description provided for @settingsProfileGoalMonthlySavings.
  ///
  /// In tr, this message translates to:
  /// **'Aylik Tasarruf'**
  String get settingsProfileGoalMonthlySavings;

  /// No description provided for @settingsProfileGoalYearlyReading.
  ///
  /// In tr, this message translates to:
  /// **'Yillik Okuma'**
  String get settingsProfileGoalYearlyReading;

  /// No description provided for @settingsProfileUnitHours.
  ///
  /// In tr, this message translates to:
  /// **'saat'**
  String get settingsProfileUnitHours;

  /// No description provided for @settingsProfileUnitDays.
  ///
  /// In tr, this message translates to:
  /// **'gun'**
  String get settingsProfileUnitDays;

  /// No description provided for @settingsProfileUnitBooks.
  ///
  /// In tr, this message translates to:
  /// **'kitap'**
  String get settingsProfileUnitBooks;

  /// No description provided for @settingsProfileSectionPreferences.
  ///
  /// In tr, this message translates to:
  /// **'Tercihler'**
  String get settingsProfileSectionPreferences;

  /// No description provided for @settingsProfileFieldLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get settingsProfileFieldLanguage;

  /// No description provided for @settingsProfileFieldTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get settingsProfileFieldTheme;

  /// No description provided for @settingsProfileUpdateButton.
  ///
  /// In tr, this message translates to:
  /// **'Profili Guncelle'**
  String get settingsProfileUpdateButton;

  /// No description provided for @settingsProfileUpdatedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Profil guncellendi'**
  String get settingsProfileUpdatedSnack;

  /// No description provided for @todayDomainFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get todayDomainFinance;

  /// No description provided for @todayDomainEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get todayDomainEducation;

  /// No description provided for @todayDomainLife.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam'**
  String get todayDomainLife;

  /// No description provided for @todayDomainVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get todayDomainVehicle;

  /// No description provided for @todayGreetingMorning.
  ///
  /// In tr, this message translates to:
  /// **'Günaydın'**
  String get todayGreetingMorning;

  /// No description provided for @todayGreetingAfternoon.
  ///
  /// In tr, this message translates to:
  /// **'Tünaydın'**
  String get todayGreetingAfternoon;

  /// No description provided for @todayGreetingEvening.
  ///
  /// In tr, this message translates to:
  /// **'İyi akşamlar'**
  String get todayGreetingEvening;

  /// No description provided for @todayGreetingNight.
  ///
  /// In tr, this message translates to:
  /// **'İyi geceler'**
  String get todayGreetingNight;

  /// No description provided for @todayStreakDays.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün'**
  String todayStreakDays(Object days);

  /// No description provided for @todaySectionQuickAdd.
  ///
  /// In tr, this message translates to:
  /// **'HIZLI GİRİŞ'**
  String get todaySectionQuickAdd;

  /// No description provided for @todayQuickChipWeight.
  ///
  /// In tr, this message translates to:
  /// **'+ kilo'**
  String get todayQuickChipWeight;

  /// No description provided for @todayQuickChipMeal.
  ///
  /// In tr, this message translates to:
  /// **'+ öğün'**
  String get todayQuickChipMeal;

  /// No description provided for @todayQuickChipTransaction.
  ///
  /// In tr, this message translates to:
  /// **'+ işlem'**
  String get todayQuickChipTransaction;

  /// No description provided for @todayQuickChipPomodoro.
  ///
  /// In tr, this message translates to:
  /// **'+ pomodoro'**
  String get todayQuickChipPomodoro;

  /// No description provided for @todayQuickChipMood.
  ///
  /// In tr, this message translates to:
  /// **'+ ruh hali'**
  String get todayQuickChipMood;

  /// No description provided for @todayQuickChipKm.
  ///
  /// In tr, this message translates to:
  /// **'+ km'**
  String get todayQuickChipKm;

  /// No description provided for @todaySectionJournal.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLÜK'**
  String get todaySectionJournal;

  /// No description provided for @todayJournalHint.
  ///
  /// In tr, this message translates to:
  /// **'Bugün aklından neler geçiyor?'**
  String get todayJournalHint;

  /// No description provided for @todayJournalSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet →'**
  String get todayJournalSave;

  /// No description provided for @todayJournalDefaultTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get todayJournalDefaultTitle;

  /// No description provided for @todayMonthJanuary.
  ///
  /// In tr, this message translates to:
  /// **'Ocak'**
  String get todayMonthJanuary;

  /// No description provided for @todayMonthFebruary.
  ///
  /// In tr, this message translates to:
  /// **'Şubat'**
  String get todayMonthFebruary;

  /// No description provided for @todayMonthMarch.
  ///
  /// In tr, this message translates to:
  /// **'Mart'**
  String get todayMonthMarch;

  /// No description provided for @todayMonthApril.
  ///
  /// In tr, this message translates to:
  /// **'Nisan'**
  String get todayMonthApril;

  /// No description provided for @todayMonthMay.
  ///
  /// In tr, this message translates to:
  /// **'Mayıs'**
  String get todayMonthMay;

  /// No description provided for @todayMonthJune.
  ///
  /// In tr, this message translates to:
  /// **'Haziran'**
  String get todayMonthJune;

  /// No description provided for @todayMonthJuly.
  ///
  /// In tr, this message translates to:
  /// **'Temmuz'**
  String get todayMonthJuly;

  /// No description provided for @todayMonthAugust.
  ///
  /// In tr, this message translates to:
  /// **'Ağustos'**
  String get todayMonthAugust;

  /// No description provided for @todayMonthSeptember.
  ///
  /// In tr, this message translates to:
  /// **'Eylül'**
  String get todayMonthSeptember;

  /// No description provided for @todayMonthOctober.
  ///
  /// In tr, this message translates to:
  /// **'Ekim'**
  String get todayMonthOctober;

  /// No description provided for @todayMonthNovember.
  ///
  /// In tr, this message translates to:
  /// **'Kasım'**
  String get todayMonthNovember;

  /// No description provided for @todayMonthDecember.
  ///
  /// In tr, this message translates to:
  /// **'Aralık'**
  String get todayMonthDecember;

  /// No description provided for @todayWeekdayMonday.
  ///
  /// In tr, this message translates to:
  /// **'Pazartesi'**
  String get todayWeekdayMonday;

  /// No description provided for @todayWeekdayTuesday.
  ///
  /// In tr, this message translates to:
  /// **'Salı'**
  String get todayWeekdayTuesday;

  /// No description provided for @todayWeekdayWednesday.
  ///
  /// In tr, this message translates to:
  /// **'Çarşamba'**
  String get todayWeekdayWednesday;

  /// No description provided for @todayWeekdayThursday.
  ///
  /// In tr, this message translates to:
  /// **'Perşembe'**
  String get todayWeekdayThursday;

  /// No description provided for @todayWeekdayFriday.
  ///
  /// In tr, this message translates to:
  /// **'Cuma'**
  String get todayWeekdayFriday;

  /// No description provided for @todayWeekdaySaturday.
  ///
  /// In tr, this message translates to:
  /// **'Cumartesi'**
  String get todayWeekdaySaturday;

  /// No description provided for @todayWeekdaySunday.
  ///
  /// In tr, this message translates to:
  /// **'Pazar'**
  String get todayWeekdaySunday;

  /// No description provided for @todayWeekdayShortMon.
  ///
  /// In tr, this message translates to:
  /// **'Pzt'**
  String get todayWeekdayShortMon;

  /// No description provided for @todayWeekdayShortTue.
  ///
  /// In tr, this message translates to:
  /// **'Sal'**
  String get todayWeekdayShortTue;

  /// No description provided for @todayWeekdayShortWed.
  ///
  /// In tr, this message translates to:
  /// **'Çar'**
  String get todayWeekdayShortWed;

  /// No description provided for @todayWeekdayShortThu.
  ///
  /// In tr, this message translates to:
  /// **'Per'**
  String get todayWeekdayShortThu;

  /// No description provided for @todayWeekdayShortFri.
  ///
  /// In tr, this message translates to:
  /// **'Cum'**
  String get todayWeekdayShortFri;

  /// No description provided for @todayWeekdayShortSat.
  ///
  /// In tr, this message translates to:
  /// **'Cmt'**
  String get todayWeekdayShortSat;

  /// No description provided for @todayWeekdayShortSun.
  ///
  /// In tr, this message translates to:
  /// **'Paz'**
  String get todayWeekdayShortSun;

  /// No description provided for @todayTabToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get todayTabToday;

  /// No description provided for @todayTabAreas.
  ///
  /// In tr, this message translates to:
  /// **'Alanlar'**
  String get todayTabAreas;

  /// No description provided for @todayTabInsights.
  ///
  /// In tr, this message translates to:
  /// **'İçgörü'**
  String get todayTabInsights;

  /// No description provided for @todayTabMe.
  ///
  /// In tr, this message translates to:
  /// **'Ben'**
  String get todayTabMe;

  /// No description provided for @todayHowComputedHeader.
  ///
  /// In tr, this message translates to:
  /// **'NASIL HESAPLANIYOR'**
  String get todayHowComputedHeader;

  /// No description provided for @todaySleepTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get todaySleepTitle;

  /// No description provided for @todaySleepManualEntryHeader.
  ///
  /// In tr, this message translates to:
  /// **'MANUEL UYKU GİRİŞİ'**
  String get todaySleepManualEntryHeader;

  /// No description provided for @todaySleepBedtime.
  ///
  /// In tr, this message translates to:
  /// **'Yatış saati'**
  String get todaySleepBedtime;

  /// No description provided for @todaySleepWaketime.
  ///
  /// In tr, this message translates to:
  /// **'Kalkış saati'**
  String get todaySleepWaketime;

  /// No description provided for @todaySleepSol.
  ///
  /// In tr, this message translates to:
  /// **'Uykuya geçiş (SOL)'**
  String get todaySleepSol;

  /// No description provided for @todaySleepWaso.
  ///
  /// In tr, this message translates to:
  /// **'Gece uyanma (WASO)'**
  String get todaySleepWaso;

  /// No description provided for @todayMinutesShort.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk'**
  String todayMinutesShort(Object count);

  /// No description provided for @todaySleepSave.
  ///
  /// In tr, this message translates to:
  /// **'Uyku verisini kaydet'**
  String get todaySleepSave;

  /// No description provided for @todaySaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get todaySaved;

  /// No description provided for @todaySectionLast7Days.
  ///
  /// In tr, this message translates to:
  /// **'SON 7 GÜN'**
  String get todaySectionLast7Days;

  /// No description provided for @todayStressTitle.
  ///
  /// In tr, this message translates to:
  /// **'Stres'**
  String get todayStressTitle;

  /// No description provided for @todayStressFactorBreakdownHeader.
  ///
  /// In tr, this message translates to:
  /// **'FAKTÖR DAĞILIMI'**
  String get todayStressFactorBreakdownHeader;

  /// No description provided for @todayStressManualInputsHeader.
  ///
  /// In tr, this message translates to:
  /// **'MANUEL GİRİŞLER (OPSİYONEL)'**
  String get todayStressManualInputsHeader;

  /// No description provided for @todayStressInputRmssd.
  ///
  /// In tr, this message translates to:
  /// **'HRV RMSSD (ms)'**
  String get todayStressInputRmssd;

  /// No description provided for @todayStressInputRestingHr.
  ///
  /// In tr, this message translates to:
  /// **'İstirahat HR (bpm)'**
  String get todayStressInputRestingHr;

  /// No description provided for @todayStressInputNasaTlx.
  ///
  /// In tr, this message translates to:
  /// **'NASA-TLX (0-100)'**
  String get todayStressInputNasaTlx;

  /// No description provided for @todayStressSave.
  ///
  /// In tr, this message translates to:
  /// **'Stres skorunu kaydet'**
  String get todayStressSave;

  /// No description provided for @todayStressFactorDefaultSuffix.
  ///
  /// In tr, this message translates to:
  /// **' (varsayılan)'**
  String get todayStressFactorDefaultSuffix;

  /// No description provided for @todayDietTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme'**
  String get todayDietTitle;

  /// No description provided for @todayDietRemainingKcal.
  ///
  /// In tr, this message translates to:
  /// **'{kcal} kcal kaldı'**
  String todayDietRemainingKcal(Object kcal);

  /// No description provided for @todayDietCustomFoodHeader.
  ///
  /// In tr, this message translates to:
  /// **'ÖZEL YEMEK EKLE'**
  String get todayDietCustomFoodHeader;

  /// No description provided for @todayDietFoodNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Yemek adı'**
  String get todayDietFoodNameHint;

  /// No description provided for @todayAddButton.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get todayAddButton;

  /// No description provided for @todayHydrationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hidrasyon'**
  String get todayHydrationTitle;

  /// No description provided for @todaySectionQuickAddShort.
  ///
  /// In tr, this message translates to:
  /// **'HIZLI EKLE'**
  String get todaySectionQuickAddShort;

  /// No description provided for @todayHydrationCustomMlHint.
  ///
  /// In tr, this message translates to:
  /// **'Özel ml'**
  String get todayHydrationCustomMlHint;

  /// No description provided for @todayHydrationTodaysLogHeader.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNÜN KAYITLARI'**
  String get todayHydrationTodaysLogHeader;

  /// No description provided for @todayHydrationRecordCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kayıt'**
  String todayHydrationRecordCount(Object count);

  /// No description provided for @todayHydrationEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıt yok.'**
  String get todayHydrationEmpty;

  /// No description provided for @todayMedsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlaç ve Takviye'**
  String get todayMedsTitle;

  /// No description provided for @todayMedsTakenCount.
  ///
  /// In tr, this message translates to:
  /// **'{taken} / {total} Alındı'**
  String todayMedsTakenCount(Object taken, Object total);

  /// No description provided for @todayMedsRemainingCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kaldı'**
  String todayMedsRemainingCount(Object count);

  /// No description provided for @todayMedsGroupMeds.
  ///
  /// In tr, this message translates to:
  /// **'İLAÇLAR'**
  String get todayMedsGroupMeds;

  /// No description provided for @todayMedsGroupSupplements.
  ///
  /// In tr, this message translates to:
  /// **'TAKVİYELER'**
  String get todayMedsGroupSupplements;

  /// No description provided for @todayMedsMissingHeader.
  ///
  /// In tr, this message translates to:
  /// **'EKSİK BUGÜN ({count})'**
  String todayMedsMissingHeader(Object count);

  /// No description provided for @todayMedsTaken.
  ///
  /// In tr, this message translates to:
  /// **'Alındı'**
  String get todayMedsTaken;

  /// No description provided for @todayMedsTapToTake.
  ///
  /// In tr, this message translates to:
  /// **'Almak için dokun'**
  String get todayMedsTapToTake;

  /// No description provided for @todayMoodTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ruh hâli takibi'**
  String get todayMoodTitle;

  /// No description provided for @todayMoodEnergyLevel.
  ///
  /// In tr, this message translates to:
  /// **'Enerji seviyesi'**
  String get todayMoodEnergyLevel;

  /// No description provided for @todayMoodAnxietyLevel.
  ///
  /// In tr, this message translates to:
  /// **'Kaygı seviyesi'**
  String get todayMoodAnxietyLevel;

  /// No description provided for @todayMoodEmotionsHeader.
  ///
  /// In tr, this message translates to:
  /// **'DUYGULAR'**
  String get todayMoodEmotionsHeader;

  /// No description provided for @todayMoodStressTriggersHeader.
  ///
  /// In tr, this message translates to:
  /// **'STRES KAYNAKLARI'**
  String get todayMoodStressTriggersHeader;

  /// No description provided for @todayMoodGratitudeHeader.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜN NEYE MİNNETTARSIN?'**
  String get todayMoodGratitudeHeader;

  /// No description provided for @todayMoodGratitudeHint.
  ///
  /// In tr, this message translates to:
  /// **'Minnet notun...'**
  String get todayMoodGratitudeHint;

  /// No description provided for @todayMoodJournalNoteHeader.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLÜK NOTU'**
  String get todayMoodJournalNoteHeader;

  /// No description provided for @todayMoodJournalNoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Bugün nasıl geçti...'**
  String get todayMoodJournalNoteHint;

  /// No description provided for @todayMoodSelectorHeader.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜN NASIL HİSSEDİYORSUN?'**
  String get todayMoodSelectorHeader;

  /// No description provided for @todayMoodLabelVeryBad.
  ///
  /// In tr, this message translates to:
  /// **'Cok Kotu'**
  String get todayMoodLabelVeryBad;

  /// No description provided for @todayMoodLabelBad.
  ///
  /// In tr, this message translates to:
  /// **'Kotu'**
  String get todayMoodLabelBad;

  /// No description provided for @todayMoodLabelNormal.
  ///
  /// In tr, this message translates to:
  /// **'Normal'**
  String get todayMoodLabelNormal;

  /// No description provided for @todayMoodLabelGood.
  ///
  /// In tr, this message translates to:
  /// **'Iyi'**
  String get todayMoodLabelGood;

  /// No description provided for @todayMoodLabelVeryGood.
  ///
  /// In tr, this message translates to:
  /// **'Cok Iyi'**
  String get todayMoodLabelVeryGood;

  /// No description provided for @todayMoodSavedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Ruh hâlin kaydedildi'**
  String get todayMoodSavedSnack;

  /// No description provided for @todaySaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get todaySaveButton;

  /// No description provided for @todayCardioTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kardiyo'**
  String get todayCardioTitle;

  /// No description provided for @todayCardioCustomMinutesHint.
  ///
  /// In tr, this message translates to:
  /// **'Özel dakika'**
  String get todayCardioCustomMinutesHint;

  /// No description provided for @todaySaveButtonAlt.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get todaySaveButtonAlt;

  /// No description provided for @todayWorkoutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman'**
  String get todayWorkoutTitle;

  /// No description provided for @todayWorkoutRestDay.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme günü — Antrenman yok.'**
  String get todayWorkoutRestDay;

  /// No description provided for @todayWorkoutSetsCompleted.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} set tamamlandı'**
  String todayWorkoutSetsCompleted(Object done, Object total);

  /// No description provided for @todayWorkoutSetLabel.
  ///
  /// In tr, this message translates to:
  /// **'Set {number}'**
  String todayWorkoutSetLabel(Object number);

  /// No description provided for @todayWorkoutRepsLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count} tekrar'**
  String todayWorkoutRepsLabel(Object count);

  /// No description provided for @todayStretchTitle.
  ///
  /// In tr, this message translates to:
  /// **'Esneme ve Mobilite'**
  String get todayStretchTitle;

  /// No description provided for @todayLifestyleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam Günlüğü'**
  String get todayLifestyleTitle;

  /// No description provided for @todayLifestyleCaffeine.
  ///
  /// In tr, this message translates to:
  /// **'Kafein'**
  String get todayLifestyleCaffeine;

  /// No description provided for @todayLifestyleCaffeineSub.
  ///
  /// In tr, this message translates to:
  /// **'bugünkü fincan'**
  String get todayLifestyleCaffeineSub;

  /// No description provided for @todayLifestyleAlcohol.
  ///
  /// In tr, this message translates to:
  /// **'Alkol'**
  String get todayLifestyleAlcohol;

  /// No description provided for @todayLifestyleAlcoholSub.
  ///
  /// In tr, this message translates to:
  /// **'bugünkü birim'**
  String get todayLifestyleAlcoholSub;

  /// No description provided for @todayLifestyleScreenTime.
  ///
  /// In tr, this message translates to:
  /// **'Ekran Süresi'**
  String get todayLifestyleScreenTime;

  /// No description provided for @todayLifestyleOutdoorTime.
  ///
  /// In tr, this message translates to:
  /// **'Dışarıda Süre'**
  String get todayLifestyleOutdoorTime;

  /// No description provided for @todayLifestyleSocial.
  ///
  /// In tr, this message translates to:
  /// **'Sosyal Etkileşim'**
  String get todayLifestyleSocial;

  /// No description provided for @todayLifestyleSocialSub.
  ///
  /// In tr, this message translates to:
  /// **'anlamlı temas'**
  String get todayLifestyleSocialSub;

  /// No description provided for @todayLifestyleStressLevel.
  ///
  /// In tr, this message translates to:
  /// **'Stres Seviyesi'**
  String get todayLifestyleStressLevel;

  /// No description provided for @todayLifestyleStressCalm.
  ///
  /// In tr, this message translates to:
  /// **'Sakin'**
  String get todayLifestyleStressCalm;

  /// No description provided for @todayLifestyleStressMax.
  ///
  /// In tr, this message translates to:
  /// **'Maks'**
  String get todayLifestyleStressMax;

  /// No description provided for @todayLifestyleNotes.
  ///
  /// In tr, this message translates to:
  /// **'Notlar'**
  String get todayLifestyleNotes;

  /// No description provided for @todayLifestyleNotesHint.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü dikkat çeken bir şey...'**
  String get todayLifestyleNotesHint;

  /// No description provided for @todayLifestyleSave.
  ///
  /// In tr, this message translates to:
  /// **'Günlüğü kaydet'**
  String get todayLifestyleSave;

  /// No description provided for @todayLifestyleSavedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam günlüğü kaydedildi'**
  String get todayLifestyleSavedSnack;

  /// No description provided for @authResetLinkSent.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlama bağlantısı {email} adresine gönderildi'**
  String authResetLinkSent(Object email);

  /// No description provided for @authResetFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlama gönderilemedi: {error}'**
  String authResetFailed(Object error);

  /// No description provided for @categoriesValueWithUnit.
  ///
  /// In tr, this message translates to:
  /// **'Değer ({unit})'**
  String categoriesValueWithUnit(Object unit);

  /// No description provided for @educationTrackerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim · {title}'**
  String educationTrackerTitle(Object title);

  /// No description provided for @financeBudgetOverLimit.
  ///
  /// In tr, this message translates to:
  /// **'%{percent} · sınır aşıldı'**
  String financeBudgetOverLimit(Object percent);

  /// No description provided for @lifeDashboardGoalsStreak.
  ///
  /// In tr, this message translates to:
  /// **'{habitCount} hedef aktif · {streak} günlük seri'**
  String lifeDashboardGoalsStreak(Object habitCount, Object streak);

  /// No description provided for @lifeHabitsTodayCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {completed}/{total} tamamlandı'**
  String lifeHabitsTodayCompleted(Object completed, Object total);

  /// No description provided for @lifeQpWeeksLeft.
  ///
  /// In tr, this message translates to:
  /// **'{weeks} hafta kaldı'**
  String lifeQpWeeksLeft(Object weeks);

  /// No description provided for @lifeQpPriority.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik {priority}'**
  String lifeQpPriority(Object priority);

  /// No description provided for @lifeQpDeleteGoalConfirm.
  ///
  /// In tr, this message translates to:
  /// **'\"{title}\" hedefini silmek istediğinden emin misin?'**
  String lifeQpDeleteGoalConfirm(Object title);

  /// No description provided for @lifeBreathingRhythmCycle.
  ///
  /// In tr, this message translates to:
  /// **'{rhythm} · döngü {cycle}/{total}'**
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total);

  /// No description provided for @lifeBreathingCyclesHeartbeat.
  ///
  /// In tr, this message translates to:
  /// **'{cycle}/{total} döngü · kalp atışı 64 → 58 bpm'**
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total);

  /// No description provided for @lifeFreedomAgeQuote.
  ///
  /// In tr, this message translates to:
  /// **'\"Şu anki tempoda — yani 4. mevsim DCA, %38 tasarruf — {age} yaşında özgürsün.\"'**
  String lifeFreedomAgeQuote(Object age);

  /// No description provided for @lifeFreedomYearsSwr.
  ///
  /// In tr, this message translates to:
  /// **'{years} yıl sonra · 4% güvenli çekim oranı'**
  String lifeFreedomYearsSwr(Object years);

  /// No description provided for @lifeMeditationProgramStarted.
  ///
  /// In tr, this message translates to:
  /// **'{title} programı başlatıldı'**
  String lifeMeditationProgramStarted(Object title);

  /// No description provided for @lifeProjectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam · {title}'**
  String lifeProjectTitle(Object title);

  /// No description provided for @lifeVisionReadQuote.
  ///
  /// In tr, this message translates to:
  /// **'\"Aralık 2025\'te yazdın, son 4 ayda 3 kez okudun. {count} paragraf hâlâ değişmemiş.\"'**
  String lifeVisionReadQuote(Object count);

  /// No description provided for @lifeCenterTodayEntries.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNKÜ KAYITLAR ({count})'**
  String lifeCenterTodayEntries(Object count);

  /// No description provided for @logEditValueUnitRecords.
  ///
  /// In tr, this message translates to:
  /// **'{value} {unit} • {count} kayıt'**
  String logEditValueUnitRecords(Object value, Object unit, Object count);

  /// No description provided for @logEditRecordsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kayıt'**
  String logEditRecordsCount(Object count);

  /// No description provided for @logEditValueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Değer: {value} {unit}'**
  String logEditValueLabel(Object value, Object unit);

  /// No description provided for @onboardingItemsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} öğe'**
  String onboardingItemsCount(Object count);

  /// No description provided for @onboardingSetupFailedRetry.
  ///
  /// In tr, this message translates to:
  /// **'Kurulum başarısız: {error}. Tekrar dene.'**
  String onboardingSetupFailedRetry(Object error);

  /// No description provided for @onboardingSetupFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kurulum başarısız: {error}'**
  String onboardingSetupFailed(Object error);

  /// No description provided for @programsDurationDays.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün'**
  String programsDurationDays(Object days);

  /// No description provided for @programsGraduationSummary.
  ///
  /// In tr, this message translates to:
  /// **'\"{programName}\" yolculuğun bitti. {completed}/{total} gün işaretledin (%{consistency} istikrar){missedSuffix}.'**
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  );

  /// No description provided for @programsGraduationMissedSuffix.
  ///
  /// In tr, this message translates to:
  /// **' · {missedDays} gün atladın'**
  String programsGraduationMissedSuffix(Object missedDays);

  /// No description provided for @programsWeeklyLetterHigh.
  ///
  /// In tr, this message translates to:
  /// **'Hafta {week} bitti ve neredeyse her gün işaretledin ({days}/7). \"{program}\" programının ritmi içine giriyorsun — bu hafta yapmadığın şey ne kadar zor olduğunu unutma. Geçen hafta belki uzaktı; şimdi alışkanlık oluyor. Bu hız muhteşem.'**
  String programsWeeklyLetterHigh(Object week, Object days, Object program);

  /// No description provided for @programsWeeklyLetterMid.
  ///
  /// In tr, this message translates to:
  /// **'Hafta {week}\'da {days}/7 gün adımı attın. Beden ve zihin adapte oluyor — yarısının üstündesin ve bu sürdürülebilir bir oran. Aksamayan günlerdeki ortak nokta neydi? Önümüzdeki hafta o ortamı korumaya çalış.'**
  String programsWeeklyLetterMid(Object week, Object days);

  /// No description provided for @programsWeeklyLetterLow.
  ///
  /// In tr, this message translates to:
  /// **'Hafta {week} için {days}/7. Az değil — sıfırdan iyi. Eksik günler için kendine yüklenme; sebep tembellik değil, tetikleyici eksik veya zorluk fazlaydı. Bir adımı küçült: mesela 10 dk yerine 3 dk dene. Bir sonraki hafta başla.'**
  String programsWeeklyLetterLow(Object week, Object days);

  /// No description provided for @programsWeeklyLetterZero.
  ///
  /// In tr, this message translates to:
  /// **'Hafta {week} kapandı. Henüz tutmadı, ve sorun değil. Çoğu insan başlangıçta düşer, kalkar, tekrar dener. Program seni beklemiyor — istediğin zaman 1. günden başlayabilirsin. Bu hafta eksik kalan sebep neydi? Onu çöz, programa dön.'**
  String programsWeeklyLetterZero(Object week);

  /// No description provided for @routinesEveryDayAt.
  ///
  /// In tr, this message translates to:
  /// **'Her gün {time}'**
  String routinesEveryDayAt(Object time);

  /// No description provided for @routinesInsightTopRoutine.
  ///
  /// In tr, this message translates to:
  /// **'{name} · son 30 günde {count} kez'**
  String routinesInsightTopRoutine(Object name, Object count);

  /// No description provided for @routinesHealthSyncCompleted.
  ///
  /// In tr, this message translates to:
  /// **'✓ {count} rutin sağlık verisinden tamamlandı.'**
  String routinesHealthSyncCompleted(Object count);

  /// No description provided for @routinesCompletedToday.
  ///
  /// In tr, this message translates to:
  /// **'✓ \"{name}\" bugün için tamamlandı'**
  String routinesCompletedToday(Object name);

  /// No description provided for @routinesCountRegistered.
  ///
  /// In tr, this message translates to:
  /// **'{total} rutin kayıtlı'**
  String routinesCountRegistered(Object total);

  /// No description provided for @routinesCountFromTemplate.
  ///
  /// In tr, this message translates to:
  /// **'{base} · şablondan ya da sıfırdan'**
  String routinesCountFromTemplate(Object base);

  /// No description provided for @routinesCountShown.
  ///
  /// In tr, this message translates to:
  /// **'{base} · {shown} gösteriliyor'**
  String routinesCountShown(Object base, Object shown);

  /// No description provided for @routinesDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" silinecek. Bu işlem geri alınabilir değil.'**
  String routinesDeleteConfirm(Object name);

  /// No description provided for @routinesReminderAt.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma {time}'**
  String routinesReminderAt(Object time);

  /// No description provided for @routinesUpdatedSnack.
  ///
  /// In tr, this message translates to:
  /// **'✓ \"{name}\" güncellendi'**
  String routinesUpdatedSnack(Object name);

  /// No description provided for @routinesCreatedSnack.
  ///
  /// In tr, this message translates to:
  /// **'✓ \"{name}\" rutini oluşturuldu'**
  String routinesCreatedSnack(Object name);

  /// No description provided for @routinesEndDate.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş: {day}.{month}.{year}'**
  String routinesEndDate(Object day, Object month, Object year);

  /// No description provided for @routinesValueCheckInTarget.
  ///
  /// In tr, this message translates to:
  /// **'Hedef: {target} · bugün ne yaptın?'**
  String routinesValueCheckInTarget(Object target);

  /// No description provided for @templatesExpertDesignsTagline.
  ///
  /// In tr, this message translates to:
  /// **'{count} uzman tasarımı · seç → özelleştir → kullan'**
  String templatesExpertDesignsTagline(Object count);

  /// No description provided for @templatesCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} şablon'**
  String templatesCount(Object count);

  /// No description provided for @templatesStepsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} adım'**
  String templatesStepsCount(Object count);

  /// No description provided for @templatesDomainTitle.
  ///
  /// In tr, this message translates to:
  /// **'{domain} · Şablon'**
  String templatesDomainTitle(Object domain);

  /// No description provided for @templatesItemsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} öğe'**
  String templatesItemsCount(Object count);

  /// No description provided for @templatesCustomizeSoon.
  ///
  /// In tr, this message translates to:
  /// **'\"{title}\" özelleştirme yakında'**
  String templatesCustomizeSoon(Object title);

  /// No description provided for @templatesNoResults.
  ///
  /// In tr, this message translates to:
  /// **'\"{query}\" için sonuç yok'**
  String templatesNoResults(Object query);

  /// No description provided for @authErrorEmailPasswordRequired.
  ///
  /// In tr, this message translates to:
  /// **'\"E-posta ve şifre gerekli.\"'**
  String get authErrorEmailPasswordRequired;

  /// No description provided for @authErrorPasswordPolicy.
  ///
  /// In tr, this message translates to:
  /// **'\"Şifre güvenlik kurallarına uymuyor.\"'**
  String get authErrorPasswordPolicy;

  /// No description provided for @authConfirmEmailNotice.
  ///
  /// In tr, this message translates to:
  /// **'\"E-postanı kontrol et — hesabını onayla.\"'**
  String get authConfirmEmailNotice;

  /// No description provided for @authErrorCredentialsMismatch.
  ///
  /// In tr, this message translates to:
  /// **'\"E-posta ya da şifre eşleşmiyor. Bir daha denemek ister misin?\"'**
  String get authErrorCredentialsMismatch;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şifre sıfırlama'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordBody.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresine sıfırlama bağlantısı gönderilecek.'**
  String get authForgotPasswordBody;

  /// No description provided for @authEmailHint.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get authEmailHint;

  /// No description provided for @authCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get authCancel;

  /// No description provided for @authSend.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get authSend;

  /// No description provided for @authErrorValidEmailRequired.
  ///
  /// In tr, this message translates to:
  /// **'\"Geçerli bir e-posta gerekli.\"'**
  String get authErrorValidEmailRequired;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS\'a\nhoş geldin.'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'\"Verilerin senin.\"'**
  String get authWelcomeSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In tr, this message translates to:
  /// **'E-POSTA'**
  String get authEmailLabel;

  /// No description provided for @authEmailSampleHint.
  ///
  /// In tr, this message translates to:
  /// **'kaan@ornek.com'**
  String get authEmailSampleHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'ŞİFRE'**
  String get authPasswordLabel;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get authForgotPasswordLink;

  /// No description provided for @authPasswordMinHint.
  ///
  /// In tr, this message translates to:
  /// **'en az 8 karakter'**
  String get authPasswordMinHint;

  /// No description provided for @authErrorLabel.
  ///
  /// In tr, this message translates to:
  /// **'HATA'**
  String get authErrorLabel;

  /// No description provided for @authCreateAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap oluştur'**
  String get authCreateAccount;

  /// No description provided for @authSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get authSignIn;

  /// No description provided for @authLegalPrefix.
  ///
  /// In tr, this message translates to:
  /// **'Devam ederek '**
  String get authLegalPrefix;

  /// No description provided for @authTermsOfUse.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım koşulları'**
  String get authTermsOfUse;

  /// No description provided for @authLegalAnd.
  ///
  /// In tr, this message translates to:
  /// **' ve '**
  String get authLegalAnd;

  /// No description provided for @authPrivacyPolicy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik politikası'**
  String get authPrivacyPolicy;

  /// No description provided for @authLegalSuffix.
  ///
  /// In tr, this message translates to:
  /// **'\'nı kabul edersin.'**
  String get authLegalSuffix;

  /// No description provided for @authSignInTab.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get authSignInTab;

  /// No description provided for @authSignUpTab.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ol'**
  String get authSignUpTab;

  /// No description provided for @routinesDeleteConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rutini sil?'**
  String get routinesDeleteConfirmTitle;

  /// No description provided for @routinesDeleteCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get routinesDeleteCancel;

  /// No description provided for @routinesDeleteConfirmButton.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get routinesDeleteConfirmButton;

  /// No description provided for @routinesCompletedSnack.
  ///
  /// In tr, this message translates to:
  /// **'✓ \"{name}\" bugün tamamlandı'**
  String routinesCompletedSnack(Object name);

  /// No description provided for @routinesDeletedSnack.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" silindi'**
  String routinesDeletedSnack(Object name);

  /// No description provided for @routinesTodayCompletedSnack.
  ///
  /// In tr, this message translates to:
  /// **'✓ \"{name}\" tamamlandı'**
  String routinesTodayCompletedSnack(Object name);

  /// No description provided for @routineReminderChannelName.
  ///
  /// In tr, this message translates to:
  /// **'Rutin hatırlatmaları'**
  String get routineReminderChannelName;

  /// No description provided for @routineReminderChannelDesc.
  ///
  /// In tr, this message translates to:
  /// **'Günlük rutinlerin için hatırlatma bildirimleri'**
  String get routineReminderChannelDesc;

  /// No description provided for @routineReminderBodyCalm.
  ///
  /// In tr, this message translates to:
  /// **'Nazik bir hatırlatma: rutinin seni bekliyor — hazır olduğunda.'**
  String get routineReminderBodyCalm;

  /// No description provided for @routineReminderBodyTough.
  ///
  /// In tr, this message translates to:
  /// **'Bahane yok. Bugünkü rutini hallet — şimdi.'**
  String get routineReminderBodyTough;

  /// No description provided for @routineReminderBodyStoic.
  ///
  /// In tr, this message translates to:
  /// **'Kontrolünde olan şu: bu rutin. Onunla ilgilen.'**
  String get routineReminderBodyStoic;

  /// No description provided for @routineReminderActionDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamamladım'**
  String get routineReminderActionDone;

  /// No description provided for @logEditTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Log · Düzenle'**
  String get logEditTopBarLabel;

  /// No description provided for @logEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Check-in'**
  String get logEditTitle;

  /// No description provided for @logEditSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Kategori ara'**
  String get logEditSearchHint;

  /// No description provided for @logEditNoValueYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz değer yok'**
  String get logEditNoValueYet;

  /// No description provided for @logEditNoRecordsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıt yok'**
  String get logEditNoRecordsYet;

  /// No description provided for @logEditSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get logEditSaveButton;

  /// No description provided for @logEditCancelButton.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get logEditCancelButton;

  /// No description provided for @logEditTextLabel.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get logEditTextLabel;

  /// No description provided for @lifeMilestoneCancelButton.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get lifeMilestoneCancelButton;

  /// No description provided for @lifeMilestoneAddButton.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get lifeMilestoneAddButton;

  /// No description provided for @healthBodyLastMeasurementMeta.
  ///
  /// In tr, this message translates to:
  /// **'SON ÖLÇÜM · BU SABAH 07:14'**
  String get healthBodyLastMeasurementMeta;

  /// No description provided for @healthVitalsLastUpdatedMeta.
  ///
  /// In tr, this message translates to:
  /// **'SON GÜNCELLEME · 04:18 · APPLE WATCH'**
  String get healthVitalsLastUpdatedMeta;

  /// No description provided for @healthBloodworkValueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Değer'**
  String get healthBloodworkValueLabel;

  /// No description provided for @healthBloodworkSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get healthBloodworkSaveButton;

  /// No description provided for @financeBudgetMonthHeader.
  ///
  /// In tr, this message translates to:
  /// **'BU AY · NİSAN'**
  String get financeBudgetMonthHeader;

  /// No description provided for @financeSubsRoleTagFinance.
  ///
  /// In tr, this message translates to:
  /// **'FİNANS'**
  String get financeSubsRoleTagFinance;

  /// No description provided for @financeSubsSectionActive.
  ///
  /// In tr, this message translates to:
  /// **'AKTİF · 5'**
  String get financeSubsSectionActive;

  /// No description provided for @financeSubsSectionUnused.
  ///
  /// In tr, this message translates to:
  /// **'KULLANILMIYOR · 2'**
  String get financeSubsSectionUnused;

  /// No description provided for @onboardingFlowLifeAppBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam Kurulumu'**
  String get onboardingFlowLifeAppBarTitle;

  /// No description provided for @onboardingFlowSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get onboardingFlowSkip;

  /// No description provided for @onboardingFlowNext.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get onboardingFlowNext;

  /// No description provided for @onboardingFlowBuilding.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturuluyor...'**
  String get onboardingFlowBuilding;

  /// No description provided for @onboardingFlowLifeIdentityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kim Olmak İstiyorsun?'**
  String get onboardingFlowLifeIdentityTitle;

  /// No description provided for @onboardingFlowLifeIdentitySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Olmaya çalıştığın kişiyi tanımla.'**
  String get onboardingFlowLifeIdentitySubtitle;

  /// No description provided for @onboardingFlowLifeIdentityHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. Kendi şartlarında yaşayan, disiplinli ve finansal bağımsız bir üretici.'**
  String get onboardingFlowLifeIdentityHint;

  /// No description provided for @onboardingFlowLifeIdentityTagsLabel.
  ///
  /// In tr, this message translates to:
  /// **'KİMLİK ETİKETLERİ'**
  String get onboardingFlowLifeIdentityTagsLabel;

  /// No description provided for @onboardingFlowLifeDomainTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam Öncelikleri'**
  String get onboardingFlowLifeDomainTitle;

  /// No description provided for @onboardingFlowLifeDomainSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Her alanın hayatındaki önemini değerlendir (1–5).'**
  String get onboardingFlowLifeDomainSubtitle;

  /// No description provided for @onboardingFlowLifeDomainHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get onboardingFlowLifeDomainHealth;

  /// No description provided for @onboardingFlowLifeDomainFinance.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get onboardingFlowLifeDomainFinance;

  /// No description provided for @onboardingFlowLifeDomainEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get onboardingFlowLifeDomainEducation;

  /// No description provided for @onboardingFlowLifeDomainRelationships.
  ///
  /// In tr, this message translates to:
  /// **'İlişkiler'**
  String get onboardingFlowLifeDomainRelationships;

  /// No description provided for @onboardingFlowLifeDomainMindset.
  ///
  /// In tr, this message translates to:
  /// **'Zihniyet'**
  String get onboardingFlowLifeDomainMindset;

  /// No description provided for @onboardingFlowLifeDomainFreedom.
  ///
  /// In tr, this message translates to:
  /// **'Özgürlük'**
  String get onboardingFlowLifeDomainFreedom;

  /// No description provided for @onboardingFlowLifeVisionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uzun Vadeli Vizyon'**
  String get onboardingFlowLifeVisionTitle;

  /// No description provided for @onboardingFlowLifeVisionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Farklı zaman ufuklarında hedefler ekle.'**
  String get onboardingFlowLifeVisionSubtitle;

  /// No description provided for @onboardingFlowLifeAddGoal.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Ekle'**
  String get onboardingFlowLifeAddGoal;

  /// No description provided for @onboardingFlowLifeGoalHorizonLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ufuk'**
  String get onboardingFlowLifeGoalHorizonLabel;

  /// No description provided for @onboardingFlowLifeGoalTitleLabel.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get onboardingFlowLifeGoalTitleLabel;

  /// No description provided for @onboardingFlowLifeGoalTargetLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ölçülebilir Hedef'**
  String get onboardingFlowLifeGoalTargetLabel;

  /// No description provided for @onboardingFlowLifeGoalTargetHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. 100 bin TL net değer'**
  String get onboardingFlowLifeGoalTargetHint;

  /// No description provided for @onboardingFlowCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get onboardingFlowCancel;

  /// No description provided for @onboardingFlowAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get onboardingFlowAdd;

  /// No description provided for @onboardingFlowLifeDirectionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Stratejik Yön'**
  String get onboardingFlowLifeDirectionTitle;

  /// No description provided for @onboardingFlowLifeDirectionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu yıl kararlarına ne yön veriyor?'**
  String get onboardingFlowLifeDirectionSubtitle;

  /// No description provided for @onboardingFlowLifePrimaryFocusLabel.
  ///
  /// In tr, this message translates to:
  /// **'BU YILKİ BİRİNCİL ODAK'**
  String get onboardingFlowLifePrimaryFocusLabel;

  /// No description provided for @onboardingFlowLifePrimaryFocusHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. Girişimimle finansal bağımsızlık inşa etmek'**
  String get onboardingFlowLifePrimaryFocusHint;

  /// No description provided for @onboardingFlowLifeChangeLabel.
  ///
  /// In tr, this message translates to:
  /// **'NE DEĞİŞMELİ'**
  String get onboardingFlowLifeChangeLabel;

  /// No description provided for @onboardingFlowLifeChangeHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. Derin çalışma seanslarını ertelemeyi bırakmak'**
  String get onboardingFlowLifeChangeHint;

  /// No description provided for @onboardingFlowLifeAlignmentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hizalama Kuralı'**
  String get onboardingFlowLifeAlignmentTitle;

  /// No description provided for @onboardingFlowLifeAlignmentSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir gün ne zaman hedeflerinle hizalı sayılmalı?'**
  String get onboardingFlowLifeAlignmentSubtitle;

  /// No description provided for @onboardingFlowLifeAlignmentMinTask.
  ///
  /// In tr, this message translates to:
  /// **'En az 1 kritik görevi tamamla'**
  String get onboardingFlowLifeAlignmentMinTask;

  /// No description provided for @onboardingFlowLifeAlignmentProductiveHours.
  ///
  /// In tr, this message translates to:
  /// **'3+ verimli saat kaydet'**
  String get onboardingFlowLifeAlignmentProductiveHours;

  /// No description provided for @onboardingFlowLifeAlignmentFollowRoutine.
  ///
  /// In tr, this message translates to:
  /// **'Günlük rutinime uy'**
  String get onboardingFlowLifeAlignmentFollowRoutine;

  /// No description provided for @onboardingFlowLifeAlignmentCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel kural'**
  String get onboardingFlowLifeAlignmentCustom;

  /// No description provided for @onboardingFlowLifeFinishButton.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam Kurulumunu Bitir'**
  String get onboardingFlowLifeFinishButton;

  /// No description provided for @onboardingFlowEducationAppBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim Kurulumu'**
  String get onboardingFlowEducationAppBarTitle;

  /// No description provided for @onboardingFlowEducationFocusTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut Odak'**
  String get onboardingFlowEducationFocusTitle;

  /// No description provided for @onboardingFlowEducationFocusSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Şu anki birincil eğitim veya kariyer hedefin nedir?'**
  String get onboardingFlowEducationFocusSubtitle;

  /// No description provided for @onboardingFlowEducationFocusUniversity.
  ///
  /// In tr, this message translates to:
  /// **'ÜNİVERSİTE'**
  String get onboardingFlowEducationFocusUniversity;

  /// No description provided for @onboardingFlowEducationFocusExam.
  ///
  /// In tr, this message translates to:
  /// **'SINAV'**
  String get onboardingFlowEducationFocusExam;

  /// No description provided for @onboardingFlowEducationFocusCareerSwitch.
  ///
  /// In tr, this message translates to:
  /// **'KARİYER DEĞİŞİMİ'**
  String get onboardingFlowEducationFocusCareerSwitch;

  /// No description provided for @onboardingFlowEducationFocusSkillBuilding.
  ///
  /// In tr, this message translates to:
  /// **'BECERİ GELİŞTİRME'**
  String get onboardingFlowEducationFocusSkillBuilding;

  /// No description provided for @onboardingFlowEducationInterestTagsLabel.
  ///
  /// In tr, this message translates to:
  /// **'İlgi Etiketleri'**
  String get onboardingFlowEducationInterestTagsLabel;

  /// No description provided for @onboardingFlowEducationWeeklyTarget.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık Hedef'**
  String get onboardingFlowEducationWeeklyTarget;

  /// No description provided for @onboardingFlowEducationItemsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma Konuları'**
  String get onboardingFlowEducationItemsTitle;

  /// No description provided for @onboardingFlowEducationItemsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Şu anda üzerinde çalıştığın dersleri, kitapları veya projeleri ekle.'**
  String get onboardingFlowEducationItemsSubtitle;

  /// No description provided for @onboardingFlowEducationAddItem.
  ///
  /// In tr, this message translates to:
  /// **'Konu Ekle'**
  String get onboardingFlowEducationAddItem;

  /// No description provided for @onboardingFlowEducationAddItemHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Kalkülüs 101, Python Kampı'**
  String get onboardingFlowEducationAddItemHint;

  /// No description provided for @onboardingFlowEducationAvailabilityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık Uygunluk'**
  String get onboardingFlowEducationAvailabilityTitle;

  /// No description provided for @onboardingFlowEducationAvailabilitySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hangi günler çalışmaya uygunsun?'**
  String get onboardingFlowEducationAvailabilitySubtitle;

  /// No description provided for @onboardingFlowDayMonday.
  ///
  /// In tr, this message translates to:
  /// **'Pazartesi'**
  String get onboardingFlowDayMonday;

  /// No description provided for @onboardingFlowDayTuesday.
  ///
  /// In tr, this message translates to:
  /// **'Salı'**
  String get onboardingFlowDayTuesday;

  /// No description provided for @onboardingFlowDayWednesday.
  ///
  /// In tr, this message translates to:
  /// **'Çarşamba'**
  String get onboardingFlowDayWednesday;

  /// No description provided for @onboardingFlowDayThursday.
  ///
  /// In tr, this message translates to:
  /// **'Perşembe'**
  String get onboardingFlowDayThursday;

  /// No description provided for @onboardingFlowDayFriday.
  ///
  /// In tr, this message translates to:
  /// **'Cuma'**
  String get onboardingFlowDayFriday;

  /// No description provided for @onboardingFlowDaySaturday.
  ///
  /// In tr, this message translates to:
  /// **'Cumartesi'**
  String get onboardingFlowDaySaturday;

  /// No description provided for @onboardingFlowDaySunday.
  ///
  /// In tr, this message translates to:
  /// **'Pazar'**
  String get onboardingFlowDaySunday;

  /// No description provided for @onboardingFlowEducationScheduleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Program Oluşturucu'**
  String get onboardingFlowEducationScheduleTitle;

  /// No description provided for @onboardingFlowEducationScheduleSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık dakikalarını eşit dağıttık. Gerekirse düzenle.'**
  String get onboardingFlowEducationScheduleSubtitle;

  /// No description provided for @onboardingFlowEducationScheduleEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz program oluşturulmadı.'**
  String get onboardingFlowEducationScheduleEmpty;

  /// No description provided for @onboardingFlowEducationReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gözden Geçir & Oluştur'**
  String get onboardingFlowEducationReviewTitle;

  /// No description provided for @onboardingFlowEducationReviewSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim ortamın hazır.'**
  String get onboardingFlowEducationReviewSubtitle;

  /// No description provided for @onboardingFlowEducationReviewFocusLabel.
  ///
  /// In tr, this message translates to:
  /// **'Odak'**
  String get onboardingFlowEducationReviewFocusLabel;

  /// No description provided for @onboardingFlowEducationReviewActiveItems.
  ///
  /// In tr, this message translates to:
  /// **'Aktif Konular'**
  String get onboardingFlowEducationReviewActiveItems;

  /// No description provided for @onboardingFlowEducationFinishButton.
  ///
  /// In tr, this message translates to:
  /// **'Kurulumu Bitir'**
  String get onboardingFlowEducationFinishButton;

  /// No description provided for @onboardingFlowFinanceAssetValueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Güncel Değer (\$)'**
  String get onboardingFlowFinanceAssetValueLabel;

  /// No description provided for @templatesLibraryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şablon Kütüphanesi'**
  String get templatesLibraryTitle;

  /// No description provided for @templatesLibraryDomainHeader.
  ///
  /// In tr, this message translates to:
  /// **'Şablonlar · {domain}'**
  String templatesLibraryDomainHeader(Object domain);

  /// No description provided for @templatesScratchRoutine.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırdan rutin'**
  String get templatesScratchRoutine;

  /// No description provided for @templatesReadyHeading.
  ///
  /// In tr, this message translates to:
  /// **'Hazır Şablonlar'**
  String get templatesReadyHeading;

  /// No description provided for @templatesRecommendCta.
  ///
  /// In tr, this message translates to:
  /// **'Nereden başlayacağını bilmiyor musun? Sana bilim-destekli bir başlangıç önereyim.'**
  String get templatesRecommendCta;

  /// No description provided for @templatesSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Şablon ara...'**
  String get templatesSearchHint;

  /// No description provided for @templatesDomainAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get templatesDomainAll;

  /// No description provided for @templatesNoMatch.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen şablon yok'**
  String get templatesNoMatch;

  /// No description provided for @templatesNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şablon bulunamadı'**
  String get templatesNotFoundTitle;

  /// No description provided for @templatesNotFoundHeading.
  ///
  /// In tr, this message translates to:
  /// **'Bu şablon mevcut değil'**
  String get templatesNotFoundHeading;

  /// No description provided for @templatesIdLabel.
  ///
  /// In tr, this message translates to:
  /// **'ID: {id}'**
  String templatesIdLabel(Object id);

  /// No description provided for @templatesSectionDescription.
  ///
  /// In tr, this message translates to:
  /// **'AÇIKLAMA'**
  String get templatesSectionDescription;

  /// No description provided for @templatesSectionWhy.
  ///
  /// In tr, this message translates to:
  /// **'NEDEN BU?'**
  String get templatesSectionWhy;

  /// No description provided for @templatesSectionContents.
  ///
  /// In tr, this message translates to:
  /// **'İÇİNDEKİLER'**
  String get templatesSectionContents;

  /// No description provided for @templatesSectionEvidence.
  ///
  /// In tr, this message translates to:
  /// **'BİLİMSEL DAYANAK'**
  String get templatesSectionEvidence;

  /// No description provided for @templatesUseCta.
  ///
  /// In tr, this message translates to:
  /// **'Bu Şablonu Kullan'**
  String get templatesUseCta;

  /// No description provided for @templatesCustomizeFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce özelleştir'**
  String get templatesCustomizeFirst;

  /// No description provided for @templatesStartStepByStep.
  ///
  /// In tr, this message translates to:
  /// **'Adım adım başlat'**
  String get templatesStartStepByStep;

  /// No description provided for @templatesSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Rutin kaydedilemedi: {error}'**
  String templatesSaveFailed(Object error);

  /// No description provided for @templatesAddedToList.
  ///
  /// In tr, this message translates to:
  /// **'✓ \"{title}\" rutin listenize eklendi'**
  String templatesAddedToList(Object title);

  /// No description provided for @templatesPlayerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Adım adım'**
  String get templatesPlayerTitle;

  /// No description provided for @templatesNoSteps.
  ///
  /// In tr, this message translates to:
  /// **'Bu şablonun adımları yok'**
  String get templatesNoSteps;

  /// No description provided for @templatesPlayerProgress.
  ///
  /// In tr, this message translates to:
  /// **'{title} · {current}/{total}'**
  String templatesPlayerProgress(Object title, Object current, Object total);

  /// No description provided for @templatesStepNumber.
  ///
  /// In tr, this message translates to:
  /// **'ADIM {number}'**
  String templatesStepNumber(Object number);

  /// No description provided for @templatesBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get templatesBack;

  /// No description provided for @templatesFinishAddRoutine.
  ///
  /// In tr, this message translates to:
  /// **'Bitir ve rutine ekle'**
  String get templatesFinishAddRoutine;

  /// No description provided for @templatesNextStep.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki adım'**
  String get templatesNextStep;

  /// No description provided for @templatesAddFailed.
  ///
  /// In tr, this message translates to:
  /// **'Eklenemedi: {error}'**
  String templatesAddFailed(Object error);

  /// No description provided for @templatesUniversalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kütüphane'**
  String get templatesUniversalTitle;

  /// No description provided for @templatesUniversalSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Şablon, panel, protokol ara…'**
  String get templatesUniversalSearchHint;

  /// No description provided for @templatesUniversalEmptyCategory.
  ///
  /// In tr, this message translates to:
  /// **'Bu kategoride içerik yok'**
  String get templatesUniversalEmptyCategory;

  /// No description provided for @categoriesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler'**
  String get categoriesTitle;

  /// No description provided for @categoriesArchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv'**
  String get categoriesArchive;

  /// No description provided for @categoriesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kategori yok'**
  String get categoriesEmptyTitle;

  /// No description provided for @categoriesEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Başlamak için ilk kategorini ekle.'**
  String get categoriesEmptyMessage;

  /// No description provided for @categoriesSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Kategori ara'**
  String get categoriesSearchHint;

  /// No description provided for @categoriesNoMatchTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşme yok'**
  String get categoriesNoMatchTitle;

  /// No description provided for @categoriesNoMatchMessage.
  ///
  /// In tr, this message translates to:
  /// **'Farklı bir arama dene.'**
  String get categoriesNoMatchMessage;

  /// No description provided for @categoriesInactive.
  ///
  /// In tr, this message translates to:
  /// **'Pasif'**
  String get categoriesInactive;

  /// No description provided for @categoriesBuiltIn.
  ///
  /// In tr, this message translates to:
  /// **'Hazır'**
  String get categoriesBuiltIn;

  /// No description provided for @categoriesUnarchived.
  ///
  /// In tr, this message translates to:
  /// **'Kategori arşivden çıkarıldı'**
  String get categoriesUnarchived;

  /// No description provided for @categoriesArchived.
  ///
  /// In tr, this message translates to:
  /// **'Kategori arşivlendi'**
  String get categoriesArchived;

  /// No description provided for @categoriesActionFailed.
  ///
  /// In tr, this message translates to:
  /// **'İşlem başarısız'**
  String get categoriesActionFailed;

  /// No description provided for @categoriesLoadFailedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler yüklenemedi'**
  String get categoriesLoadFailedTitle;

  /// No description provided for @categoriesTryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen tekrar dene.'**
  String get categoriesTryAgain;

  /// No description provided for @categoriesNewCategory.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Kategori'**
  String get categoriesNewCategory;

  /// No description provided for @categoriesFieldTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get categoriesFieldTitle;

  /// No description provided for @categoriesFieldType.
  ///
  /// In tr, this message translates to:
  /// **'Tip'**
  String get categoriesFieldType;

  /// No description provided for @categoriesTypeBoolean.
  ///
  /// In tr, this message translates to:
  /// **'Boolean (yap / yapma)'**
  String get categoriesTypeBoolean;

  /// No description provided for @categoriesTypeNumeric.
  ///
  /// In tr, this message translates to:
  /// **'Sayısal (kg, dk, ₺, adet)'**
  String get categoriesTypeNumeric;

  /// No description provided for @categoriesTypeText.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get categoriesTypeText;

  /// No description provided for @categoriesTypeScale.
  ///
  /// In tr, this message translates to:
  /// **'Skala (1-10, 0-5)'**
  String get categoriesTypeScale;

  /// No description provided for @categoriesFieldUnit.
  ///
  /// In tr, this message translates to:
  /// **'Birim'**
  String get categoriesFieldUnit;

  /// No description provided for @categoriesFieldMin.
  ///
  /// In tr, this message translates to:
  /// **'Min'**
  String get categoriesFieldMin;

  /// No description provided for @categoriesFieldMax.
  ///
  /// In tr, this message translates to:
  /// **'Max'**
  String get categoriesFieldMax;

  /// No description provided for @categoriesFieldColor.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get categoriesFieldColor;

  /// No description provided for @categoriesFieldIcon.
  ///
  /// In tr, this message translates to:
  /// **'İkon'**
  String get categoriesFieldIcon;

  /// No description provided for @categoriesCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get categoriesCancel;

  /// No description provided for @categoriesCreate.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur'**
  String get categoriesCreate;

  /// No description provided for @categoriesNameRequired.
  ///
  /// In tr, this message translates to:
  /// **'İsim gerekli'**
  String get categoriesNameRequired;

  /// No description provided for @categoriesNameTaken.
  ///
  /// In tr, this message translates to:
  /// **'İsim zaten kullanılıyor'**
  String get categoriesNameTaken;

  /// No description provided for @categoriesCreated.
  ///
  /// In tr, this message translates to:
  /// **'Kategori oluşturuldu'**
  String get categoriesCreated;

  /// No description provided for @categoriesCreateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kategori oluşturulamadı'**
  String get categoriesCreateFailed;

  /// No description provided for @categoriesTypeShortBoolean.
  ///
  /// In tr, this message translates to:
  /// **'Boolean'**
  String get categoriesTypeShortBoolean;

  /// No description provided for @categoriesTypeShortScale.
  ///
  /// In tr, this message translates to:
  /// **'Skala'**
  String get categoriesTypeShortScale;

  /// No description provided for @categoriesTypeShortNumeric.
  ///
  /// In tr, this message translates to:
  /// **'Sayısal'**
  String get categoriesTypeShortNumeric;

  /// No description provided for @categoriesDetailFallback.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get categoriesDetailFallback;

  /// No description provided for @categoriesNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Kategori bulunamadı'**
  String get categoriesNotFound;

  /// No description provided for @categoriesDetailHeader.
  ///
  /// In tr, this message translates to:
  /// **'Kategori · {title}'**
  String categoriesDetailHeader(Object title);

  /// No description provided for @categoriesSectionDetails.
  ///
  /// In tr, this message translates to:
  /// **'Detaylar'**
  String get categoriesSectionDetails;

  /// No description provided for @categoriesActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get categoriesActive;

  /// No description provided for @categoriesSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get categoriesSave;

  /// No description provided for @categoriesSectionLogs.
  ///
  /// In tr, this message translates to:
  /// **'Log Kayıtları'**
  String get categoriesSectionLogs;

  /// No description provided for @categoriesNoEntries.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıt yok.'**
  String get categoriesNoEntries;

  /// No description provided for @categoriesSectionPlans.
  ///
  /// In tr, this message translates to:
  /// **'Planlar'**
  String get categoriesSectionPlans;

  /// No description provided for @categoriesAddPlan.
  ///
  /// In tr, this message translates to:
  /// **'Plan ekle'**
  String get categoriesAddPlan;

  /// No description provided for @categoriesNoPlans.
  ///
  /// In tr, this message translates to:
  /// **'Henüz plan yok.'**
  String get categoriesNoPlans;

  /// No description provided for @categoriesYes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get categoriesYes;

  /// No description provided for @categoriesNo.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get categoriesNo;

  /// No description provided for @categoriesSourceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: {source}'**
  String categoriesSourceLabel(Object source);

  /// No description provided for @categoriesFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get categoriesFilterAll;

  /// No description provided for @categoriesCadenceDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get categoriesCadenceDaily;

  /// No description provided for @categoriesCadenceWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get categoriesCadenceWeekly;

  /// No description provided for @categoriesCadenceMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get categoriesCadenceMonthly;

  /// No description provided for @categoriesCadenceYearly.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık'**
  String get categoriesCadenceYearly;

  /// No description provided for @categoriesFilterWithNotes.
  ///
  /// In tr, this message translates to:
  /// **'Notlu'**
  String get categoriesFilterWithNotes;

  /// No description provided for @categoriesFilterRecent.
  ///
  /// In tr, this message translates to:
  /// **'Yeni'**
  String get categoriesFilterRecent;

  /// No description provided for @categoriesFilter7d.
  ///
  /// In tr, this message translates to:
  /// **'7g'**
  String get categoriesFilter7d;

  /// No description provided for @categoriesFilter30d.
  ///
  /// In tr, this message translates to:
  /// **'30g'**
  String get categoriesFilter30d;

  /// No description provided for @categoriesFilter90d.
  ///
  /// In tr, this message translates to:
  /// **'90g'**
  String get categoriesFilter90d;

  /// No description provided for @categoriesSummaryCount.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt'**
  String get categoriesSummaryCount;

  /// No description provided for @categoriesSummaryTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get categoriesSummaryTotal;

  /// No description provided for @categoriesSummaryAvg.
  ///
  /// In tr, this message translates to:
  /// **'Ort.'**
  String get categoriesSummaryAvg;

  /// No description provided for @categoriesNewEntry.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Kayıt'**
  String get categoriesNewEntry;

  /// No description provided for @categoriesEditEntry.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı Düzenle'**
  String get categoriesEditEntry;

  /// No description provided for @categoriesPickDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get categoriesPickDate;

  /// No description provided for @categoriesCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get categoriesCompleted;

  /// No description provided for @categoriesFieldNote.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get categoriesFieldNote;

  /// No description provided for @categoriesFieldSource.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak'**
  String get categoriesFieldSource;

  /// No description provided for @categoriesDeleteConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kategori silinsin mi?'**
  String get categoriesDeleteConfirmTitle;

  /// No description provided for @categoriesDeleteConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu kategori altındaki tüm kayıtlar silinecek.'**
  String get categoriesDeleteConfirmBody;

  /// No description provided for @categoriesDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get categoriesDelete;

  /// No description provided for @categoriesNewPlan.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Plan'**
  String get categoriesNewPlan;

  /// No description provided for @categoriesEditPlan.
  ///
  /// In tr, this message translates to:
  /// **'Planı Düzenle'**
  String get categoriesEditPlan;

  /// No description provided for @categoriesFieldCadence.
  ///
  /// In tr, this message translates to:
  /// **'Sıklık'**
  String get categoriesFieldCadence;

  /// No description provided for @categoriesFieldDetailOptional.
  ///
  /// In tr, this message translates to:
  /// **'Detay (opsiyonel)'**
  String get categoriesFieldDetailOptional;

  /// No description provided for @categoriesDeletePlanTitle.
  ///
  /// In tr, this message translates to:
  /// **'Plan silinsin mi?'**
  String get categoriesDeletePlanTitle;

  /// No description provided for @categoriesDeletePlanBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu plan kalıcı olarak silinecek.'**
  String get categoriesDeletePlanBody;

  /// No description provided for @onboardingStepOf.
  ///
  /// In tr, this message translates to:
  /// **'ADIM {step} / {total}'**
  String onboardingStepOf(Object step, Object total);

  /// No description provided for @onboardingBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get onboardingBack;

  /// No description provided for @onboardingContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get onboardingContinue;

  /// No description provided for @onboardingInitialize.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS\'u Başlat'**
  String get onboardingInitialize;

  /// No description provided for @onboardingOptionalSuffix.
  ///
  /// In tr, this message translates to:
  /// **'(opsiyonel)'**
  String get onboardingOptionalSuffix;

  /// No description provided for @onboardingStepActorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktör'**
  String get onboardingStepActorTitle;

  /// No description provided for @onboardingStepActorSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Biyometrik verilerin, LifeOS\'un hesapladığı her metriğin temelidir.'**
  String get onboardingStepActorSubtitle;

  /// No description provided for @onboardingGenderLabel.
  ///
  /// In tr, this message translates to:
  /// **'CİNSİYET'**
  String get onboardingGenderLabel;

  /// No description provided for @onboardingGenderMale.
  ///
  /// In tr, this message translates to:
  /// **'Erkek'**
  String get onboardingGenderMale;

  /// No description provided for @onboardingGenderFemale.
  ///
  /// In tr, this message translates to:
  /// **'Kadın'**
  String get onboardingGenderFemale;

  /// No description provided for @onboardingAgeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yaş'**
  String get onboardingAgeLabel;

  /// No description provided for @onboardingUnitYears.
  ///
  /// In tr, this message translates to:
  /// **'yıl'**
  String get onboardingUnitYears;

  /// No description provided for @onboardingHeightLabel.
  ///
  /// In tr, this message translates to:
  /// **'Boy'**
  String get onboardingHeightLabel;

  /// No description provided for @onboardingUnitCm.
  ///
  /// In tr, this message translates to:
  /// **'cm'**
  String get onboardingUnitCm;

  /// No description provided for @onboardingUnitFt.
  ///
  /// In tr, this message translates to:
  /// **'ft'**
  String get onboardingUnitFt;

  /// No description provided for @onboardingWeightLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ağırlık'**
  String get onboardingWeightLabel;

  /// No description provided for @onboardingUnitKg.
  ///
  /// In tr, this message translates to:
  /// **'kg'**
  String get onboardingUnitKg;

  /// No description provided for @onboardingUnitLb.
  ///
  /// In tr, this message translates to:
  /// **'lb'**
  String get onboardingUnitLb;

  /// No description provided for @onboardingStepEngineTitle.
  ///
  /// In tr, this message translates to:
  /// **'Motor'**
  String get onboardingStepEngineTitle;

  /// No description provided for @onboardingStepEngineSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut hastalıklar, ilaçlar ve takviyeler — AI önerilerini güvenli ve sana özel tutmak için kullanılır.'**
  String get onboardingStepEngineSubtitle;

  /// No description provided for @onboardingConditionsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık durumları'**
  String get onboardingConditionsLabel;

  /// No description provided for @onboardingConditionsHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. astım, hipertansiyon'**
  String get onboardingConditionsHint;

  /// No description provided for @onboardingMedicationsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılan ilaçlar'**
  String get onboardingMedicationsLabel;

  /// No description provided for @onboardingMedicationNamePlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'İlaç adı'**
  String get onboardingMedicationNamePlaceholder;

  /// No description provided for @onboardingMedicationDosePlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'Doz (örn. 10 mg)'**
  String get onboardingMedicationDosePlaceholder;

  /// No description provided for @onboardingMedicationFreqPlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'Sıklık (örn. günde 1)'**
  String get onboardingMedicationFreqPlaceholder;

  /// No description provided for @onboardingSupplementsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Takviyeler'**
  String get onboardingSupplementsLabel;

  /// No description provided for @onboardingSupplementNamePlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'Takviye adı'**
  String get onboardingSupplementNamePlaceholder;

  /// No description provided for @onboardingSupplementDosePlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'Doz (örn. 1000 IU)'**
  String get onboardingSupplementDosePlaceholder;

  /// No description provided for @onboardingSupplementFreqPlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'Sıklık (örn. her gün)'**
  String get onboardingSupplementFreqPlaceholder;

  /// No description provided for @onboardingAllergiesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Alerjiler'**
  String get onboardingAllergiesLabel;

  /// No description provided for @onboardingAllergiesHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. fıstık, penisilin'**
  String get onboardingAllergiesHint;

  /// No description provided for @onboardingStepMotionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hareket'**
  String get onboardingStepMotionTitle;

  /// No description provided for @onboardingStepMotionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktivite seviyeni ve düzenli antrenman yaptığın günleri belirle.'**
  String get onboardingStepMotionSubtitle;

  /// No description provided for @onboardingActivityLevelLabel.
  ///
  /// In tr, this message translates to:
  /// **'AKTİVİTE SEVİYESİ'**
  String get onboardingActivityLevelLabel;

  /// No description provided for @onboardingActivitySedentary.
  ///
  /// In tr, this message translates to:
  /// **'Hareketsiz'**
  String get onboardingActivitySedentary;

  /// No description provided for @onboardingActivitySedentaryDesc.
  ///
  /// In tr, this message translates to:
  /// **'Masa başı iş, çoğunlukla oturarak.'**
  String get onboardingActivitySedentaryDesc;

  /// No description provided for @onboardingActivityLight.
  ///
  /// In tr, this message translates to:
  /// **'Az aktif'**
  String get onboardingActivityLight;

  /// No description provided for @onboardingActivityLightDesc.
  ///
  /// In tr, this message translates to:
  /// **'Haftada 1–3 hafif antrenman.'**
  String get onboardingActivityLightDesc;

  /// No description provided for @onboardingActivityModerate.
  ///
  /// In tr, this message translates to:
  /// **'Orta düzeyde aktif'**
  String get onboardingActivityModerate;

  /// No description provided for @onboardingActivityModerateDesc.
  ///
  /// In tr, this message translates to:
  /// **'Haftada 3–5 orta yoğunlukta antrenman.'**
  String get onboardingActivityModerateDesc;

  /// No description provided for @onboardingActivityVery.
  ///
  /// In tr, this message translates to:
  /// **'Çok aktif'**
  String get onboardingActivityVery;

  /// No description provided for @onboardingActivityVeryDesc.
  ///
  /// In tr, this message translates to:
  /// **'Haftada 6+ yoğun antrenman.'**
  String get onboardingActivityVeryDesc;

  /// No description provided for @onboardingActivitySuper.
  ///
  /// In tr, this message translates to:
  /// **'Süper aktif'**
  String get onboardingActivitySuper;

  /// No description provided for @onboardingActivitySuperDesc.
  ///
  /// In tr, this message translates to:
  /// **'Sporcu / fiziksel iş.'**
  String get onboardingActivitySuperDesc;

  /// No description provided for @onboardingWorkoutDaysLabel.
  ///
  /// In tr, this message translates to:
  /// **'ANTRENMAN GÜNLERİ'**
  String get onboardingWorkoutDaysLabel;

  /// No description provided for @onboardingDayMon.
  ///
  /// In tr, this message translates to:
  /// **'Pt'**
  String get onboardingDayMon;

  /// No description provided for @onboardingDayTue.
  ///
  /// In tr, this message translates to:
  /// **'Sa'**
  String get onboardingDayTue;

  /// No description provided for @onboardingDayWed.
  ///
  /// In tr, this message translates to:
  /// **'Ça'**
  String get onboardingDayWed;

  /// No description provided for @onboardingDayThu.
  ///
  /// In tr, this message translates to:
  /// **'Pe'**
  String get onboardingDayThu;

  /// No description provided for @onboardingDayFri.
  ///
  /// In tr, this message translates to:
  /// **'Cu'**
  String get onboardingDayFri;

  /// No description provided for @onboardingDaySat.
  ///
  /// In tr, this message translates to:
  /// **'Ct'**
  String get onboardingDaySat;

  /// No description provided for @onboardingDaySun.
  ///
  /// In tr, this message translates to:
  /// **'Pa'**
  String get onboardingDaySun;

  /// No description provided for @onboardingStepRechargeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yenilenme'**
  String get onboardingStepRechargeTitle;

  /// No description provided for @onboardingStepRechargeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaliteli uyku, diğer tüm metriklerin temelidir.'**
  String get onboardingStepRechargeSubtitle;

  /// No description provided for @onboardingSleepTargetLabel.
  ///
  /// In tr, this message translates to:
  /// **'Uyku hedefi'**
  String get onboardingSleepTargetLabel;

  /// No description provided for @onboardingUnitHours.
  ///
  /// In tr, this message translates to:
  /// **'sa'**
  String get onboardingUnitHours;

  /// No description provided for @onboardingScheduleLabel.
  ///
  /// In tr, this message translates to:
  /// **'UYKU DÜZENİ'**
  String get onboardingScheduleLabel;

  /// No description provided for @onboardingBedtimeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yatma zamanı'**
  String get onboardingBedtimeLabel;

  /// No description provided for @onboardingWakeUpLabel.
  ///
  /// In tr, this message translates to:
  /// **'Uyanma'**
  String get onboardingWakeUpLabel;

  /// No description provided for @onboardingStepNorthStarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kutup Yıldızı'**
  String get onboardingStepNorthStarTitle;

  /// No description provided for @onboardingStepNorthStarSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yönünü seç. Gerisini biz hesaplarız.'**
  String get onboardingStepNorthStarSubtitle;

  /// No description provided for @onboardingGoalLose.
  ///
  /// In tr, this message translates to:
  /// **'Kilo Ver'**
  String get onboardingGoalLose;

  /// No description provided for @onboardingGoalLoseDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yağsız kütleyi koruyarak sürdürülebilir kalori açığı.'**
  String get onboardingGoalLoseDesc;

  /// No description provided for @onboardingGoalMaintain.
  ///
  /// In tr, this message translates to:
  /// **'Koru'**
  String get onboardingGoalMaintain;

  /// No description provided for @onboardingGoalMaintainDesc.
  ///
  /// In tr, this message translates to:
  /// **'Sabit kilo; performans ve toparlanmaya odaklan.'**
  String get onboardingGoalMaintainDesc;

  /// No description provided for @onboardingGoalGain.
  ///
  /// In tr, this message translates to:
  /// **'Kilo Al'**
  String get onboardingGoalGain;

  /// No description provided for @onboardingGoalGainDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kas gelişimine yönelik kalori fazlası.'**
  String get onboardingGoalGainDesc;

  /// No description provided for @onboardingDailyFuelLabel.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLÜK YAKITIN'**
  String get onboardingDailyFuelLabel;

  /// No description provided for @onboardingDailyCalories.
  ///
  /// In tr, this message translates to:
  /// **'{calories} kcal'**
  String onboardingDailyCalories(Object calories);

  /// No description provided for @onboardingBmrLabel.
  ///
  /// In tr, this message translates to:
  /// **'BMR'**
  String get onboardingBmrLabel;

  /// No description provided for @onboardingTdeeLabel.
  ///
  /// In tr, this message translates to:
  /// **'TDEE'**
  String get onboardingTdeeLabel;

  /// No description provided for @onboardingProteinLabel.
  ///
  /// In tr, this message translates to:
  /// **'PROTEİN'**
  String get onboardingProteinLabel;

  /// No description provided for @onboardingProteinGrams.
  ///
  /// In tr, this message translates to:
  /// **'{grams} g'**
  String onboardingProteinGrams(Object grams);

  /// No description provided for @resetPasswordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre belirle'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordBody.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın için yeni bir şifre gir.'**
  String get resetPasswordBody;

  /// No description provided for @resetPasswordSubmit.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi güncelle'**
  String get resetPasswordSubmit;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Şifren güncellendi.'**
  String get resetPasswordSuccess;

  /// No description provided for @resetPasswordFailed.
  ///
  /// In tr, this message translates to:
  /// **'Şifre güncellenemedi. Lütfen tekrar dene.'**
  String get resetPasswordFailed;

  /// No description provided for @onb2HeroTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hayatının tamamını gören tek AI.'**
  String get onb2HeroTitle;

  /// No description provided for @onb2HeroQuote.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir şey cihazından çıkmaz.'**
  String get onb2HeroQuote;

  /// No description provided for @onb2Proof1T.
  ///
  /// In tr, this message translates to:
  /// **'Şifreli'**
  String get onb2Proof1T;

  /// No description provided for @onb2Proof1D.
  ///
  /// In tr, this message translates to:
  /// **'SQLCipher ile cihazda kilitli. Bulut opsiyonel.'**
  String get onb2Proof1D;

  /// No description provided for @onb2Proof2T.
  ///
  /// In tr, this message translates to:
  /// **'Hesapsız'**
  String get onb2Proof2T;

  /// No description provided for @onb2Proof2D.
  ///
  /// In tr, this message translates to:
  /// **'E-posta yok. İlk saniyeden tam kullanım.'**
  String get onb2Proof2D;

  /// No description provided for @onb2Proof3T.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz-içi AI'**
  String get onb2Proof3T;

  /// No description provided for @onb2Proof3D.
  ///
  /// In tr, this message translates to:
  /// **'Gemma senin telefonunda çalışır — sunucu yok.'**
  String get onb2Proof3D;

  /// No description provided for @onb2Disclaimer.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS bir sağlık uygulaması değildir; teşhis ya da tedavi sunmaz. Gösterilen örüntüler korelasyondur, nedensellik değil.'**
  String get onb2Disclaimer;

  /// No description provided for @onb2DisclaimerAck.
  ///
  /// In tr, this message translates to:
  /// **'Anladım'**
  String get onb2DisclaimerAck;

  /// No description provided for @onb2Start.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get onb2Start;

  /// No description provided for @onb2IntentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şu an en çok neyi düzeltmek istiyorsun?'**
  String get onb2IntentTitle;

  /// No description provided for @onb2IntentSub.
  ///
  /// In tr, this message translates to:
  /// **'Birini seç — twin\'in buradan başlar. Sonra her zaman değiştirebilirsin.'**
  String get onb2IntentSub;

  /// No description provided for @onb2IntentSleep.
  ///
  /// In tr, this message translates to:
  /// **'Daha iyi uyku'**
  String get onb2IntentSleep;

  /// No description provided for @onb2IntentSleepD.
  ///
  /// In tr, this message translates to:
  /// **'Düzen + dinlenme'**
  String get onb2IntentSleepD;

  /// No description provided for @onb2IntentEnergy.
  ///
  /// In tr, this message translates to:
  /// **'Daha çok enerji'**
  String get onb2IntentEnergy;

  /// No description provided for @onb2IntentEnergyD.
  ///
  /// In tr, this message translates to:
  /// **'Hareket + beslenme'**
  String get onb2IntentEnergyD;

  /// No description provided for @onb2IntentMoney.
  ///
  /// In tr, this message translates to:
  /// **'Para kontrolü'**
  String get onb2IntentMoney;

  /// No description provided for @onb2IntentMoneyD.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe + tasarruf'**
  String get onb2IntentMoneyD;

  /// No description provided for @onb2IntentFocus.
  ///
  /// In tr, this message translates to:
  /// **'Odak / öğrenme'**
  String get onb2IntentFocus;

  /// No description provided for @onb2IntentFocusD.
  ///
  /// In tr, this message translates to:
  /// **'Derin çalışma'**
  String get onb2IntentFocusD;

  /// No description provided for @onb2IntentHabit.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlık tutarlılığı'**
  String get onb2IntentHabit;

  /// No description provided for @onb2IntentHabitD.
  ///
  /// In tr, this message translates to:
  /// **'Rutin + seri'**
  String get onb2IntentHabitD;

  /// No description provided for @onb2IntentBalance.
  ///
  /// In tr, this message translates to:
  /// **'Genel denge'**
  String get onb2IntentBalance;

  /// No description provided for @onb2IntentBalanceD.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi biraz'**
  String get onb2IntentBalanceD;

  /// No description provided for @onb2SkipForNow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik geç'**
  String get onb2SkipForNow;

  /// No description provided for @onb2Continue.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get onb2Continue;

  /// No description provided for @onb2ContextTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç hafif soru.'**
  String get onb2ContextTitle;

  /// No description provided for @onb2ContextSub.
  ///
  /// In tr, this message translates to:
  /// **'Ağır şeyler (ilaç, biometri) sonra — ilgili özelliği ilk kullandığında.'**
  String get onb2ContextSub;

  /// No description provided for @onb2BedtimeQ.
  ///
  /// In tr, this message translates to:
  /// **'Genelde kaçta yatıyorsun?'**
  String get onb2BedtimeQ;

  /// No description provided for @onb2BedBefore22.
  ///
  /// In tr, this message translates to:
  /// **'22:00 önce'**
  String get onb2BedBefore22;

  /// No description provided for @onb2BedAfter01.
  ///
  /// In tr, this message translates to:
  /// **'01:00 sonra'**
  String get onb2BedAfter01;

  /// No description provided for @onb2WakeQ.
  ///
  /// In tr, this message translates to:
  /// **'Kalkış hedefin?'**
  String get onb2WakeQ;

  /// No description provided for @onb2WakeVariable.
  ///
  /// In tr, this message translates to:
  /// **'değişken'**
  String get onb2WakeVariable;

  /// No description provided for @onb2SleepTargetLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hedef uyku süresi'**
  String get onb2SleepTargetLabel;

  /// No description provided for @onb2SkipStep.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get onb2SkipStep;

  /// No description provided for @onb2TwinForming.
  ///
  /// In tr, this message translates to:
  /// **'Twin\'in kuruluyor.'**
  String get onb2TwinForming;

  /// No description provided for @onb2TwinFormingSub.
  ///
  /// In tr, this message translates to:
  /// **'Seçimlerinden gerçek bir başlangıç dokuyorum.'**
  String get onb2TwinFormingSub;

  /// No description provided for @onb2SeedRoutineSub.
  ///
  /// In tr, this message translates to:
  /// **'3 adım · günlük'**
  String get onb2SeedRoutineSub;

  /// No description provided for @onb2SeedTrackingT.
  ///
  /// In tr, this message translates to:
  /// **'Takip hazır'**
  String get onb2SeedTrackingT;

  /// No description provided for @onb2SeedTrackingD.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı ekleme + manuel ya da HealthKit'**
  String get onb2SeedTrackingD;

  /// No description provided for @onb2SeedInsightT.
  ///
  /// In tr, this message translates to:
  /// **'İlk içgörü hedefi'**
  String get onb2SeedInsightT;

  /// No description provided for @onb2SeedInsightD.
  ///
  /// In tr, this message translates to:
  /// **'5 günlük veriyle ilk örüntün'**
  String get onb2SeedInsightD;

  /// No description provided for @onb2Ready.
  ///
  /// In tr, this message translates to:
  /// **'Hazır'**
  String get onb2Ready;

  /// No description provided for @onb2RoutineSleep.
  ///
  /// In tr, this message translates to:
  /// **'Akşam sarma rutini'**
  String get onb2RoutineSleep;

  /// No description provided for @onb2RoutineEnergy.
  ///
  /// In tr, this message translates to:
  /// **'Sabah enerji rutini'**
  String get onb2RoutineEnergy;

  /// No description provided for @onb2RoutineMoney.
  ///
  /// In tr, this message translates to:
  /// **'Akşam harcama kaydı'**
  String get onb2RoutineMoney;

  /// No description provided for @onb2RoutineFocus.
  ///
  /// In tr, this message translates to:
  /// **'Derin odak bloğu'**
  String get onb2RoutineFocus;

  /// No description provided for @onb2RoutineHabit.
  ///
  /// In tr, this message translates to:
  /// **'Günlük çapa rutini'**
  String get onb2RoutineHabit;

  /// No description provided for @onb2RoutineBalance.
  ///
  /// In tr, this message translates to:
  /// **'Akşam denge rutini'**
  String get onb2RoutineBalance;

  /// No description provided for @onb2FirstTouchTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için tek dokunuş.'**
  String get onb2FirstTouchTitle;

  /// No description provided for @onb2FirstTouchSub.
  ///
  /// In tr, this message translates to:
  /// **'Suyunu logla — twin\'in öğrenmeye buradan başlar.'**
  String get onb2FirstTouchSub;

  /// No description provided for @onb2WaterCup.
  ///
  /// In tr, this message translates to:
  /// **'Bir bardak su'**
  String get onb2WaterCup;

  /// No description provided for @onb2WaterHint.
  ///
  /// In tr, this message translates to:
  /// **'İçtikçe doldur · hedef 2.5 L'**
  String get onb2WaterHint;

  /// No description provided for @onb2FirstLogCelebrate.
  ///
  /// In tr, this message translates to:
  /// **'İlk logun düştü. Twin\'in öğrenmeye başladı — 5 günlük veriyle ilk örüntünü gösterecek.'**
  String get onb2FirstLogCelebrate;

  /// No description provided for @onb2DoLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra yaparım'**
  String get onb2DoLater;

  /// No description provided for @onb2NotifTitle.
  ///
  /// In tr, this message translates to:
  /// **'Akşam rutinini hatırlatalım mı?'**
  String get onb2NotifTitle;

  /// No description provided for @onb2NotifSub.
  ///
  /// In tr, this message translates to:
  /// **'Mentor\'unun sesinden, günde en fazla 1 bildirim. İstediğin an kapatırsın.'**
  String get onb2NotifSub;

  /// No description provided for @onb2NotifPreviewApp.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS · Mentor'**
  String get onb2NotifPreviewApp;

  /// No description provided for @onb2NotifPreviewBody.
  ///
  /// In tr, this message translates to:
  /// **'\"Akşam sarma vakti yaklaşıyor. Bugünü kapatmaya hazır mısın?\"'**
  String get onb2NotifPreviewBody;

  /// No description provided for @onb2NotifFootnote.
  ///
  /// In tr, this message translates to:
  /// **'Spam yok. Sadece seçtiğin rutinin saatinde, tek nazik dokunuş.'**
  String get onb2NotifFootnote;

  /// No description provided for @onb2NotifDecline.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik kapalı'**
  String get onb2NotifDecline;

  /// No description provided for @onb2NotifAccept.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlat'**
  String get onb2NotifAccept;

  /// No description provided for @onb2PaywallTitle.
  ///
  /// In tr, this message translates to:
  /// **'Twin\'in derinleşsin mi?'**
  String get onb2PaywallTitle;

  /// No description provided for @onb2PaywallSub.
  ///
  /// In tr, this message translates to:
  /// **'Free ile sınırsız başlayabilirsin. Pro daha derin analiz açar.'**
  String get onb2PaywallSub;

  /// No description provided for @onb2FreeFeatures.
  ///
  /// In tr, this message translates to:
  /// **'5 alan takip · hızlı ekleme · haftalık özet · 5 aktif rutin'**
  String get onb2FreeFeatures;

  /// No description provided for @onb2ProFeatures.
  ///
  /// In tr, this message translates to:
  /// **'Sınırsız rutin · günlük cihaz-içi AI · alanlar-arası korelasyon · HealthKit · aylık özet · şifreli sync'**
  String get onb2ProFeatures;

  /// No description provided for @onb2ContinueFree.
  ///
  /// In tr, this message translates to:
  /// **'Free ile devam et'**
  String get onb2ContinueFree;

  /// No description provided for @onb2TryPro.
  ///
  /// In tr, this message translates to:
  /// **'Pro\'yu dene'**
  String get onb2TryPro;

  /// No description provided for @todayNowKickerRoutine.
  ///
  /// In tr, this message translates to:
  /// **'ŞİMDİ · RUTİN'**
  String get todayNowKickerRoutine;

  /// No description provided for @todayNowKickerBreak.
  ///
  /// In tr, this message translates to:
  /// **'ŞİMDİ · ARA VER'**
  String get todayNowKickerBreak;

  /// No description provided for @todayNowKickerEvening.
  ///
  /// In tr, this message translates to:
  /// **'ŞİMDİ · GÜN SONU'**
  String get todayNowKickerEvening;

  /// No description provided for @todayNowMoodSub.
  ///
  /// In tr, this message translates to:
  /// **'öğle check-in · 10 saniye'**
  String get todayNowMoodSub;

  /// No description provided for @todayNowEveningTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünü 5 dakika anlat.'**
  String get todayNowEveningTitle;

  /// No description provided for @todayNowEveningSub.
  ///
  /// In tr, this message translates to:
  /// **'Z-Raporu · sesli ya da yazılı'**
  String get todayNowEveningSub;

  /// No description provided for @todayNowStartZ.
  ///
  /// In tr, this message translates to:
  /// **'Z-Raporu\'na başla'**
  String get todayNowStartZ;

  /// No description provided for @todayNowTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get todayNowTomorrow;

  /// No description provided for @todayNowComplete.
  ///
  /// In tr, this message translates to:
  /// **'Tamamla'**
  String get todayNowComplete;

  /// No description provided for @todayNowSnooze.
  ///
  /// In tr, this message translates to:
  /// **'Ertele'**
  String get todayNowSnooze;

  /// No description provided for @todayNowAllDone.
  ///
  /// In tr, this message translates to:
  /// **'Bugün tamam — sadece nabzı izle.'**
  String get todayNowAllDone;

  /// No description provided for @todayNowTodayTag.
  ///
  /// In tr, this message translates to:
  /// **'bugün'**
  String get todayNowTodayTag;

  /// No description provided for @todaySectionPulse.
  ///
  /// In tr, this message translates to:
  /// **'Alan nabzı'**
  String get todaySectionPulse;

  /// No description provided for @todayArchiveRow.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv — geçmiş günler'**
  String get todayArchiveRow;

  /// No description provided for @pw2Hero.
  ///
  /// In tr, this message translates to:
  /// **'Twin\'in derinleşsin.'**
  String get pw2Hero;

  /// No description provided for @pw2HeroSub.
  ///
  /// In tr, this message translates to:
  /// **'Free ile sınırsız başlarsın. Pro, alanlar-arası korelasyonu ve günlük cihaz-içi analizi açar.'**
  String get pw2HeroSub;

  /// No description provided for @pw2TableTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dürüst karşılaştırma'**
  String get pw2TableTitle;

  /// No description provided for @pw2RowDomains.
  ///
  /// In tr, this message translates to:
  /// **'5 alan temel takip'**
  String get pw2RowDomains;

  /// No description provided for @pw2RowQuickAdd.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı ekleme'**
  String get pw2RowQuickAdd;

  /// No description provided for @pw2RowWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık özet'**
  String get pw2RowWeekly;

  /// No description provided for @pw2RowRoutines.
  ///
  /// In tr, this message translates to:
  /// **'Aktif rutin'**
  String get pw2RowRoutines;

  /// No description provided for @pw2RowAiJournal.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz-içi AI günlük analiz'**
  String get pw2RowAiJournal;

  /// No description provided for @pw2RowCross.
  ///
  /// In tr, this message translates to:
  /// **'Alanlar-arası korelasyon'**
  String get pw2RowCross;

  /// No description provided for @pw2RowHealth.
  ///
  /// In tr, this message translates to:
  /// **'HealthKit / Health Connect'**
  String get pw2RowHealth;

  /// No description provided for @pw2RowMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık özet'**
  String get pw2RowMonthly;

  /// No description provided for @pw2RowVoiceZ.
  ///
  /// In tr, this message translates to:
  /// **'Sesli Z-Raporu'**
  String get pw2RowVoiceZ;

  /// No description provided for @pw2RowAnalytics.
  ///
  /// In tr, this message translates to:
  /// **'Gelişmiş analitik'**
  String get pw2RowAnalytics;

  /// No description provided for @pw2RowSync.
  ///
  /// In tr, this message translates to:
  /// **'Şifreli bulut sync + yedek'**
  String get pw2RowSync;

  /// No description provided for @pw2RowExport.
  ///
  /// In tr, this message translates to:
  /// **'Veri dışa aktarımı'**
  String get pw2RowExport;

  /// No description provided for @pw2TrialTitle.
  ///
  /// In tr, this message translates to:
  /// **'14 günlük deneme · ne zaman ne olur'**
  String get pw2TrialTitle;

  /// No description provided for @pw2TrialNoSurprise.
  ///
  /// In tr, this message translates to:
  /// **'Sürpriz yok. Tarihler net.'**
  String get pw2TrialNoSurprise;

  /// No description provided for @pw2TrialN1T.
  ///
  /// In tr, this message translates to:
  /// **'Bugün · tam erişim açıldı'**
  String get pw2TrialN1T;

  /// No description provided for @pw2TrialN1D.
  ///
  /// In tr, this message translates to:
  /// **'{date} · Pro tüm özellikler'**
  String pw2TrialN1D(Object date);

  /// No description provided for @pw2TrialN2T.
  ///
  /// In tr, this message translates to:
  /// **'12. gün · hatırlatma'**
  String get pw2TrialN2T;

  /// No description provided for @pw2TrialN2D.
  ///
  /// In tr, this message translates to:
  /// **'{date} · \"2 gün sonra ücretlendirme\" bildirimi'**
  String pw2TrialN2D(Object date);

  /// No description provided for @pw2TrialN3T.
  ///
  /// In tr, this message translates to:
  /// **'14. gün · ücretlendirme başlar'**
  String get pw2TrialN3T;

  /// No description provided for @pw2TrialN3D.
  ///
  /// In tr, this message translates to:
  /// **'{date} · iptal etmezsen mağaza tahsil eder'**
  String pw2TrialN3D(Object date);

  /// No description provided for @pw2TrialCta.
  ///
  /// In tr, this message translates to:
  /// **'14 gün ücretsiz dene'**
  String get pw2TrialCta;

  /// No description provided for @pw2GoPro.
  ///
  /// In tr, this message translates to:
  /// **'Pro\'ya geç'**
  String get pw2GoPro;

  /// No description provided for @pw2GoPlus.
  ///
  /// In tr, this message translates to:
  /// **'Plus\'a geç'**
  String get pw2GoPlus;

  /// No description provided for @pw2PriceCaption.
  ///
  /// In tr, this message translates to:
  /// **'{price}/ay · otomatik yenilenir · istediğin an iptal'**
  String pw2PriceCaption(Object price);

  /// No description provided for @pw2NoTrialNote.
  ///
  /// In tr, this message translates to:
  /// **'Deneme bu üründe yok — ama Free her zaman tam ve süresiz. İstersen önce onu yaşa.'**
  String get pw2NoTrialNote;

  /// No description provided for @pw2StoreFailMsg.
  ///
  /// In tr, this message translates to:
  /// **'Mağazaya ulaşılamadı. Fiyatlar yüklenemedi — bağlantını kontrol et.'**
  String get pw2StoreFailMsg;

  /// No description provided for @pw2CtaWaitsPrice.
  ///
  /// In tr, this message translates to:
  /// **'fiyat yüklenince aktif olur'**
  String get pw2CtaWaitsPrice;

  /// No description provided for @pw2FreeWorks.
  ///
  /// In tr, this message translates to:
  /// **'Free her zaman tam ve süresiz çalışır — fiyat yüklenemese bile.'**
  String get pw2FreeWorks;

  /// No description provided for @pw2FreePrice.
  ///
  /// In tr, this message translates to:
  /// **'₺0'**
  String get pw2FreePrice;

  /// No description provided for @twinStateEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz tanışıyoruz. Besledikçe netleşeceğim.'**
  String get twinStateEmpty;

  /// No description provided for @twinStateSparse.
  ///
  /// In tr, this message translates to:
  /// **'Şekil almaya başladım — birkaç gün daha.'**
  String get twinStateSparse;

  /// No description provided for @twinStateRich.
  ///
  /// In tr, this message translates to:
  /// **'Seni iyi tanıyorum. Sormak istediğin bir şey var mı?'**
  String get twinStateRich;

  /// No description provided for @twinStateDormant.
  ///
  /// In tr, this message translates to:
  /// **'Buradayım, beklerim. Hazır olduğunda dönersin.'**
  String get twinStateDormant;

  /// No description provided for @twinLabel.
  ///
  /// In tr, this message translates to:
  /// **'TWIN\'İN'**
  String get twinLabel;

  /// No description provided for @healthConnectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık verilerini bağla'**
  String get healthConnectTitle;

  /// No description provided for @healthConnectBody.
  ///
  /// In tr, this message translates to:
  /// **'Adım, uyku, kalp atışı ve antrenmanlarını {source}\'tan otomatik getir. Verilerin cihazında şifreli kalır.'**
  String healthConnectBody(String source);

  /// No description provided for @healthConnectCta.
  ///
  /// In tr, this message translates to:
  /// **'Bağlan'**
  String get healthConnectCta;

  /// No description provided for @healthConnectConnected.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı'**
  String get healthConnectConnected;

  /// No description provided for @healthConnectSyncNow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi senkronla'**
  String get healthConnectSyncNow;

  /// No description provided for @healthConnectSyncing.
  ///
  /// In tr, this message translates to:
  /// **'Senkronlanıyor…'**
  String get healthConnectSyncing;

  /// No description provided for @healthConnectStepsToday.
  ///
  /// In tr, this message translates to:
  /// **'bugün {steps} adım'**
  String healthConnectStepsToday(String steps);

  /// No description provided for @healthConnectDenied.
  ///
  /// In tr, this message translates to:
  /// **'İzin gerekli — Ayarlar\'dan sağlık erişimini aç.'**
  String get healthConnectDenied;

  /// No description provided for @healthSourceApple.
  ///
  /// In tr, this message translates to:
  /// **'Apple Health'**
  String get healthSourceApple;

  /// No description provided for @healthSourceAndroid.
  ///
  /// In tr, this message translates to:
  /// **'Health Connect'**
  String get healthSourceAndroid;

  /// No description provided for @routinesTodayHealthTrackedTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık verinden otomatik tamamlanır'**
  String get routinesTodayHealthTrackedTooltip;

  /// No description provided for @healthCoachEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Verilerini logladıkça koçun burada konuşmaya başlar.'**
  String get healthCoachEmpty;

  /// No description provided for @healthReadinessEmptyHint.
  ///
  /// In tr, this message translates to:
  /// **'Apple Health bağla ya da gün içi log ekle — hazırlık skorun ve metriklerin gerçek verinle burada oluşur.'**
  String get healthReadinessEmptyHint;

  /// No description provided for @healthEmptyToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için kayıt yok. Gün içi loglarını ekledikçe burada görünür.'**
  String get healthEmptyToday;

  /// No description provided for @healthEmptyWorkout.
  ///
  /// In tr, this message translates to:
  /// **'Henüz antrenman kaydı yok.'**
  String get healthEmptyWorkout;

  /// No description provided for @healthEmptyNutrition.
  ///
  /// In tr, this message translates to:
  /// **'Henüz öğün kaydı yok.'**
  String get healthEmptyNutrition;

  /// No description provided for @healthEmptySleep.
  ///
  /// In tr, this message translates to:
  /// **'Henüz uyku kaydı yok.'**
  String get healthEmptySleep;

  /// No description provided for @healthEmptyMedication.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ilaç veya supplement kaydı yok.'**
  String get healthEmptyMedication;

  /// No description provided for @healthEmptyBloodwork.
  ///
  /// In tr, this message translates to:
  /// **'Henüz tahlil kaydı yok.'**
  String get healthEmptyBloodwork;

  /// No description provided for @healthEmptyMeasurementHistory.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ölçüm kaydı yok.'**
  String get healthEmptyMeasurementHistory;

  /// No description provided for @healthEmptyLogCta.
  ///
  /// In tr, this message translates to:
  /// **'Log ekle'**
  String get healthEmptyLogCta;

  /// No description provided for @educationMentorEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Çalışmalarını logladıkça mentorun burada konuşmaya başlar.'**
  String get educationMentorEmpty;

  /// No description provided for @educationHeroEmptyHint.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma logladıkça haftalık toplamın ve günlük dağılımın burada oluşur.'**
  String get educationHeroEmptyHint;

  /// No description provided for @educationEmptyToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için çalışma kaydı yok.'**
  String get educationEmptyToday;

  /// No description provided for @educationEmptyCourses.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kurs eklemedin.'**
  String get educationEmptyCourses;

  /// No description provided for @educationEmptyBooks.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kitap eklemedin.'**
  String get educationEmptyBooks;

  /// No description provided for @educationEmptyPomodoro.
  ///
  /// In tr, this message translates to:
  /// **'Henüz pomodoro seansı yok.'**
  String get educationEmptyPomodoro;

  /// No description provided for @educationEmptyPlan.
  ///
  /// In tr, this message translates to:
  /// **'Henüz haftalık plan yok.'**
  String get educationEmptyPlan;

  /// No description provided for @educationEmptyReview.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirme için en az birkaç günlük çalışma verisi gerekir.'**
  String get educationEmptyReview;

  /// No description provided for @educationEmptyAddCta.
  ///
  /// In tr, this message translates to:
  /// **'Görev / şablon ekle'**
  String get educationEmptyAddCta;

  /// No description provided for @miscVehicleEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz araç eklemedin. Yakıt, servis ve maliyetlerini tek yerde takip etmek için aracını ekle.'**
  String get miscVehicleEmpty;

  /// No description provided for @miscVehicleEmptyCta.
  ///
  /// In tr, this message translates to:
  /// **'Araç ekle'**
  String get miscVehicleEmptyCta;

  /// No description provided for @healthBloodworkEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz tahlil eklemedin. Panel sonuçlarını girdiğinde marker\'ların, referans aralıkların ve trendlerin burada görünür.'**
  String get healthBloodworkEmpty;

  /// No description provided for @healthVitalsEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yaşamsal sinyaller, Apple Health veya Health Connect bağlandığında ya da veri girdikçe burada görünür.'**
  String get healthVitalsEmptyMessage;

  /// No description provided for @healthBodyMeasurementsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz vücut ölçümü yok. İlk ölçümünü kaydettiğinde kilo, bel, yağ ve kas trendlerin burada görünecek.'**
  String get healthBodyMeasurementsEmpty;

  /// No description provided for @weeklyEssenceEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık özetin için henüz yeterli veri yok. Ruh hâli, odak ve alışkanlıklarını takip ettikçe bu haftanın özü burada belirir.'**
  String get weeklyEssenceEmpty;

  /// No description provided for @weeklyReflectionEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz refleksiyon yok. Hafta boyunca notlar ve girdiler biriktikçe rehberli sorular ve içgörüler burada görünür.'**
  String get weeklyReflectionEmpty;

  /// No description provided for @weeklyThemesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Tema bulutu için henüz yeterli kayıt yok. Daha fazla girdi ekledikçe son 30 gününün öne çıkan temaları burada belirir.'**
  String get weeklyThemesEmpty;

  /// No description provided for @lifeFreedomEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Özgürlük simülatörü gerçek net değer ve birikim verilerinle çalışır. Finans bölümüne varlıklarını ve aylık birikimini ekledikçe ne zaman finansal özgürlüğe ulaşacağını burada görürsün.'**
  String get lifeFreedomEmptyMessage;

  /// No description provided for @lifeProjectMilestonesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kilometre taşı eklenmedi. Bu projeyi düzenleyerek hedeflerini ekle.'**
  String get lifeProjectMilestonesEmpty;

  /// No description provided for @lifeProjectResourcesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kaynak eklenmedi. Bu proje için bütçe ve zaman gibi kaynakları ekle.'**
  String get lifeProjectResourcesEmpty;

  /// No description provided for @lifeProjectDeadline.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih: {date}'**
  String lifeProjectDeadline(String date);

  /// No description provided for @alignSuggestPushTask.
  ///
  /// In tr, this message translates to:
  /// **'Bugün bir kritik görevi tamamla.'**
  String get alignSuggestPushTask;

  /// No description provided for @alignSuggestFixPhysical.
  ///
  /// In tr, this message translates to:
  /// **'Fiziksel rutinini toparla.'**
  String get alignSuggestFixPhysical;

  /// No description provided for @alignSuggestControlSpending.
  ///
  /// In tr, this message translates to:
  /// **'Harcamanı kontrol et.'**
  String get alignSuggestControlSpending;

  /// No description provided for @alignSuggestLogGoals.
  ///
  /// In tr, this message translates to:
  /// **'Uzun vadeli hedeflerin için bir şey kaydet.'**
  String get alignSuggestLogGoals;

  /// No description provided for @alignSuggestImproveSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku kaliteni yükselt.'**
  String get alignSuggestImproveSleep;

  /// No description provided for @alignSuggestSolidDiscipline.
  ///
  /// In tr, this message translates to:
  /// **'Bugün disiplinin sağlam.'**
  String get alignSuggestSolidDiscipline;

  /// No description provided for @backupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle ve Geri Yükle'**
  String get backupTitle;

  /// No description provided for @backupLoadingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor'**
  String get backupLoadingTitle;

  /// No description provided for @backupLoadingMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme araçları hazırlanıyor...'**
  String get backupLoadingMessage;

  /// No description provided for @backupToolsUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme araçları kullanılamıyor'**
  String get backupToolsUnavailable;

  /// No description provided for @backupSectionBackup.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle'**
  String get backupSectionBackup;

  /// No description provided for @backupExportToFile.
  ///
  /// In tr, this message translates to:
  /// **'Yedeği dosyaya aktar'**
  String get backupExportToFile;

  /// No description provided for @backupExportedTo.
  ///
  /// In tr, this message translates to:
  /// **'Şuraya aktarıldı: {path}'**
  String backupExportedTo(String path);

  /// No description provided for @backupLastExport.
  ///
  /// In tr, this message translates to:
  /// **'Son aktarım: {path}'**
  String backupLastExport(String path);

  /// No description provided for @backupExportedAt.
  ///
  /// In tr, this message translates to:
  /// **'Aktarım zamanı: {dateTime}'**
  String backupExportedAt(String dateTime);

  /// No description provided for @backupSectionRestore.
  ///
  /// In tr, this message translates to:
  /// **'Geri Yükle'**
  String get backupSectionRestore;

  /// No description provided for @backupRestoreMode.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme modu'**
  String get backupRestoreMode;

  /// No description provided for @backupModeReplace.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get backupModeReplace;

  /// No description provided for @backupModeMerge.
  ///
  /// In tr, this message translates to:
  /// **'Birleştir'**
  String get backupModeMerge;

  /// No description provided for @backupMergeComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Birleştirme yakında geliyor.'**
  String get backupMergeComingSoon;

  /// No description provided for @backupFilePickerUnsupported.
  ///
  /// In tr, this message translates to:
  /// **'Dosya seçici henüz desteklenmiyor'**
  String get backupFilePickerUnsupported;

  /// No description provided for @backupChooseFile.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası seç'**
  String get backupChooseFile;

  /// No description provided for @backupPasteFilePath.
  ///
  /// In tr, this message translates to:
  /// **'Dosya yolunu yapıştır'**
  String get backupPasteFilePath;

  /// No description provided for @backupLoadPreview.
  ///
  /// In tr, this message translates to:
  /// **'Önizlemeyi yükle'**
  String get backupLoadPreview;

  /// No description provided for @backupReplaceWarning.
  ///
  /// In tr, this message translates to:
  /// **'Değiştirme yerel verilerin üzerine yazar.'**
  String get backupReplaceWarning;

  /// No description provided for @backupRestoreButton.
  ///
  /// In tr, this message translates to:
  /// **'Yedeği geri yükle'**
  String get backupRestoreButton;

  /// No description provided for @backupPreviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get backupPreviewTitle;

  /// No description provided for @backupPreviewSchema.
  ///
  /// In tr, this message translates to:
  /// **'Şema: {version}'**
  String backupPreviewSchema(String version);

  /// No description provided for @backupPreviewExportedAt.
  ///
  /// In tr, this message translates to:
  /// **'Aktarım zamanı: {date}'**
  String backupPreviewExportedAt(String date);

  /// No description provided for @backupPreviewCategories.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler: {count}'**
  String backupPreviewCategories(int count);

  /// No description provided for @backupPreviewEntries.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar: {count}'**
  String backupPreviewEntries(int count);

  /// No description provided for @backupPreviewPlans.
  ///
  /// In tr, this message translates to:
  /// **'Planlar: {count}'**
  String backupPreviewPlans(int count);

  /// No description provided for @backupPreviewNotes.
  ///
  /// In tr, this message translates to:
  /// **'Notlar: {count}'**
  String backupPreviewNotes(int count);

  /// No description provided for @backupPreviewSkippedInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Atlanan geçersiz: {count}'**
  String backupPreviewSkippedInvalid(int count);

  /// No description provided for @backupRestoreDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedek geri yüklensin mi?'**
  String get backupRestoreDialogTitle;

  /// No description provided for @backupRestoreDialogBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem yerel verileri değiştirir. Güvenli bir yedeğinizin olduğundan emin olun.'**
  String get backupRestoreDialogBody;

  /// No description provided for @backupCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get backupCancel;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Geri Yükle'**
  String get backupRestoreConfirm;

  /// No description provided for @backupRestoreCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme tamamlandı'**
  String get backupRestoreCompleted;

  /// No description provided for @privacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik ve Veriler'**
  String get privacyTitle;

  /// No description provided for @privacyYourDataTitle.
  ///
  /// In tr, this message translates to:
  /// **'Verileriniz'**
  String get privacyYourDataTitle;

  /// No description provided for @privacyYourDataBody1.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS verilerinizi öncelikli olarak cihazınızda saklar.'**
  String get privacyYourDataBody1;

  /// No description provided for @privacyYourDataBody2.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar, kategoriler, planlar ve notlar uygulama deposu kullanılarak yerel olarak saklanır.'**
  String get privacyYourDataBody2;

  /// No description provided for @privacyYourDataBody3.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir veri satılmaz veya üçüncü taraflarla paylaşılmaz.'**
  String get privacyYourDataBody3;

  /// No description provided for @privacySyncTitle.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyon (İsteğe Bağlı)'**
  String get privacySyncTitle;

  /// No description provided for @privacySyncBody1.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyonu etkinleştirirseniz, cihazlarınızı eşitli tutmak için verileriniz bulut hesabınıza kopyalanır.'**
  String get privacySyncBody1;

  /// No description provided for @privacySyncBody2.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyon çakışmaları, veri kaybını önlemek için güvenli bir şekilde çözülür.'**
  String get privacySyncBody2;

  /// No description provided for @privacySyncBody3.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS\'u senkronizasyonu etkinleştirmeden de kullanabilirsiniz.'**
  String get privacySyncBody3;

  /// No description provided for @privacyBackupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme ve Dışa Aktarma'**
  String get privacyBackupTitle;

  /// No description provided for @privacyBackupBody1.
  ///
  /// In tr, this message translates to:
  /// **'Verilerinizi istediğiniz zaman dışa aktarabilirsiniz.'**
  String get privacyBackupBody1;

  /// No description provided for @privacyBackupBody2.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyaları yerel olarak saklanır ve tamamen sizin kontrolünüzdedir.'**
  String get privacyBackupBody2;

  /// No description provided for @privacyBackupBody3.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılan dosyalar hassas bilgiler içerebilir.'**
  String get privacyBackupBody3;

  /// No description provided for @privacyLogsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlükler ve Tanılama'**
  String get privacyLogsTitle;

  /// No description provided for @privacyLogsBody1.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS, sorunları tanılamaya yardımcı olmak için cihazınızda teknik günlükler tutar.'**
  String get privacyLogsBody1;

  /// No description provided for @privacyLogsBody2.
  ///
  /// In tr, this message translates to:
  /// **'Günlükler, hata ayıklama için gerekmedikçe kişisel içerik içermez.'**
  String get privacyLogsBody2;

  /// No description provided for @privacyDiagnosticsLogsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tanılama günlükleri'**
  String get privacyDiagnosticsLogsLabel;

  /// No description provided for @privacyVerbosityQuiet.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz'**
  String get privacyVerbosityQuiet;

  /// No description provided for @privacyVerbosityNormal.
  ///
  /// In tr, this message translates to:
  /// **'Normal'**
  String get privacyVerbosityNormal;

  /// No description provided for @privacyVerbosityVerbose.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntılı'**
  String get privacyVerbosityVerbose;

  /// No description provided for @privacyVerbosityHelp.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz yalnızca uyarıları ve hataları günlüğe kaydeder. Ayrıntılı, destek için daha fazla ayrıntı ekler.'**
  String get privacyVerbosityHelp;

  /// No description provided for @privacyControlTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kontrol Sizde'**
  String get privacyControlTitle;

  /// No description provided for @privacyControlBody1.
  ///
  /// In tr, this message translates to:
  /// **'Verileri istediğiniz zaman silin veya arşivleyin'**
  String get privacyControlBody1;

  /// No description provided for @privacyControlBody2.
  ///
  /// In tr, this message translates to:
  /// **'Verilerinizi dışa aktarın veya geri yükleyin'**
  String get privacyControlBody2;

  /// No description provided for @privacyControlBody3.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyonu devre dışı bırakın'**
  String get privacyControlBody3;

  /// No description provided for @privacyControlBody4.
  ///
  /// In tr, this message translates to:
  /// **'Günlükleri temizleyin'**
  String get privacyControlBody4;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyButton.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikasını Görüntüle'**
  String get privacyPolicyButton;

  /// No description provided for @healthConnectAppleHealthDescription.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik veri senkronizasyonu için Apple Health\'e bağlanın'**
  String get healthConnectAppleHealthDescription;

  /// No description provided for @healthConnectHealthConnectDescription.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik veri senkronizasyonu için Google Health Connect\'e bağlanın'**
  String get healthConnectHealthConnectDescription;

  /// No description provided for @healthConnectLastSync.
  ///
  /// In tr, this message translates to:
  /// **'Son senkronizasyon: {time}'**
  String healthConnectLastSync(String time);

  /// No description provided for @healthConnectDataPermissions.
  ///
  /// In tr, this message translates to:
  /// **'Veri İzinleri'**
  String get healthConnectDataPermissions;

  /// No description provided for @healthConnectPermissionDenied.
  ///
  /// In tr, this message translates to:
  /// **'{metric} için izin reddedildi'**
  String healthConnectPermissionDenied(String metric);

  /// No description provided for @healthConnectConflictResolutionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Veri Çakışması Çözümü'**
  String get healthConnectConflictResolutionTitle;

  /// No description provided for @healthConnectConflictResolutionDescription.
  ///
  /// In tr, this message translates to:
  /// **'Aynı metrik için hem manuel hem otomatik veri bulunduğunda:'**
  String get healthConnectConflictResolutionDescription;

  /// No description provided for @healthConnectPreferAutomaticLabel.
  ///
  /// In tr, this message translates to:
  /// **'Otomatiği tercih et (varsayılan)'**
  String get healthConnectPreferAutomaticLabel;

  /// No description provided for @healthConnectPreferAutomaticDescription.
  ///
  /// In tr, this message translates to:
  /// **'Giyilebilir cihaz/API verisini kullanır. Manuel girişler referans olarak saklanır.'**
  String get healthConnectPreferAutomaticDescription;

  /// No description provided for @healthConnectPreferManualLabel.
  ///
  /// In tr, this message translates to:
  /// **'Manueli tercih et'**
  String get healthConnectPreferManualLabel;

  /// No description provided for @healthConnectPreferManualDescription.
  ///
  /// In tr, this message translates to:
  /// **'İkisi de varken manuel girişler otomatik veriyi geçersiz kılar.'**
  String get healthConnectPreferManualDescription;

  /// No description provided for @healthConnectPrivacyNote.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık verileriniz cihazınızda yerel olarak saklanır ve herhangi bir bulut senkronizasyonundan önce şifrelenir. Sağlık verilerinizi asla üçüncü taraflarla paylaşmayız.'**
  String get healthConnectPrivacyNote;

  /// No description provided for @healthConnectMetricSteps.
  ///
  /// In tr, this message translates to:
  /// **'Adımlar'**
  String get healthConnectMetricSteps;

  /// No description provided for @healthConnectMetricWorkouts.
  ///
  /// In tr, this message translates to:
  /// **'Antrenmanlar'**
  String get healthConnectMetricWorkouts;

  /// No description provided for @healthConnectMetricActiveMinutes.
  ///
  /// In tr, this message translates to:
  /// **'Aktif Dakikalar'**
  String get healthConnectMetricActiveMinutes;

  /// No description provided for @healthConnectMetricSleepDuration.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Süresi'**
  String get healthConnectMetricSleepDuration;

  /// No description provided for @healthConnectMetricSleepStages.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Evreleri'**
  String get healthConnectMetricSleepStages;

  /// No description provided for @healthConnectMetricRestingHeartRate.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme Kalp Atışı'**
  String get healthConnectMetricRestingHeartRate;

  /// No description provided for @healthConnectMetricHrv.
  ///
  /// In tr, this message translates to:
  /// **'HRV (RMSSD)'**
  String get healthConnectMetricHrv;

  /// No description provided for @healthConnectMetricSpo2.
  ///
  /// In tr, this message translates to:
  /// **'SpO2'**
  String get healthConnectMetricSpo2;

  /// No description provided for @healthConnectMetricBloodPressure.
  ///
  /// In tr, this message translates to:
  /// **'Kan Basıncı'**
  String get healthConnectMetricBloodPressure;

  /// No description provided for @quickAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı Ekle'**
  String get quickAddTitle;

  /// No description provided for @quickAddDateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tarih: {date}'**
  String quickAddDateLabel(String date);

  /// No description provided for @quickAddEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sabitlenmiş kategori yok'**
  String get quickAddEmptyTitle;

  /// No description provided for @quickAddEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı Ekle\'yi kullanmak için kategori sabitleyin.'**
  String get quickAddEmptyMessage;

  /// No description provided for @quickAddAddAllFilled.
  ///
  /// In tr, this message translates to:
  /// **'Doldurulanları Ekle'**
  String get quickAddAddAllFilled;

  /// No description provided for @quickAddNothingToAdd.
  ///
  /// In tr, this message translates to:
  /// **'Eklenecek bir şey yok'**
  String get quickAddNothingToAdd;

  /// No description provided for @quickAddAddedEntries.
  ///
  /// In tr, this message translates to:
  /// **'{count} kayıt eklendi'**
  String quickAddAddedEntries(int count);

  /// No description provided for @quickAddInvalidNumber.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz sayı'**
  String get quickAddInvalidNumber;

  /// No description provided for @quickAddNoteTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get quickAddNoteTooltip;

  /// No description provided for @quickAddDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get quickAddDone;

  /// No description provided for @quickAddTextLabel.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get quickAddTextLabel;

  /// No description provided for @quickAddValueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Değer'**
  String get quickAddValueLabel;

  /// No description provided for @quickAddNoteLabel.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get quickAddNoteLabel;

  /// No description provided for @quickAddAddedSingle.
  ///
  /// In tr, this message translates to:
  /// **'Eklendi: {title}'**
  String quickAddAddedSingle(String title);

  /// No description provided for @quickAddAddButton.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get quickAddAddButton;

  /// No description provided for @quickAddUndo.
  ///
  /// In tr, this message translates to:
  /// **'GERİ AL'**
  String get quickAddUndo;

  /// No description provided for @quickAddUndone.
  ///
  /// In tr, this message translates to:
  /// **'Geri alındı'**
  String get quickAddUndone;

  /// No description provided for @educationWeeklyReviewCoachEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla çalışma logladıkça mentorun bu verilere dayalı kişisel öneriler sunmaya başlar.'**
  String get educationWeeklyReviewCoachEmpty;

  /// No description provided for @healthScoreEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlık skorun gerçek sağlık verinle hesaplanır. Apple Health bağla ya da uyku/aktivite/HRV logla — skorun burada oluşur.'**
  String get healthScoreEmptyMessage;

  /// No description provided for @healthScoreEmptyCta.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık verisi bağla'**
  String get healthScoreEmptyCta;

  /// No description provided for @financeDeleteConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sil?'**
  String get financeDeleteConfirmTitle;

  /// No description provided for @financeDeleteConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu kalemi silmek istediğine emin misin? Geri alınamaz.'**
  String get financeDeleteConfirmBody;

  /// No description provided for @financeDeleteCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get financeDeleteCancel;

  /// No description provided for @financeDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get financeDeleteConfirm;

  /// No description provided for @healthStressHistoryEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz stres kaydı yok'**
  String get healthStressHistoryEmpty;

  /// No description provided for @healthTrainingEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz antrenman programı yok. İlkini ekleyerek başla.'**
  String get healthTrainingEmpty;

  /// No description provided for @healthTrainingNewProgram.
  ///
  /// In tr, this message translates to:
  /// **'Yeni program'**
  String get healthTrainingNewProgram;

  /// No description provided for @healthTrainingEditProgram.
  ///
  /// In tr, this message translates to:
  /// **'Programı düzenle'**
  String get healthTrainingEditProgram;

  /// No description provided for @healthTrainingProgramName.
  ///
  /// In tr, this message translates to:
  /// **'Program adı'**
  String get healthTrainingProgramName;

  /// No description provided for @healthTrainingTypeStrength.
  ///
  /// In tr, this message translates to:
  /// **'Kuvvet'**
  String get healthTrainingTypeStrength;

  /// No description provided for @healthTrainingTypeCardio.
  ///
  /// In tr, this message translates to:
  /// **'Kardiyo'**
  String get healthTrainingTypeCardio;

  /// No description provided for @healthTrainingTypeStretch.
  ///
  /// In tr, this message translates to:
  /// **'Esneme'**
  String get healthTrainingTypeStretch;

  /// No description provided for @healthTrainingTypeSport.
  ///
  /// In tr, this message translates to:
  /// **'Spor'**
  String get healthTrainingTypeSport;

  /// No description provided for @healthTrainingWeeklyFrequency.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık sıklık'**
  String get healthTrainingWeeklyFrequency;

  /// No description provided for @healthTrainingDurationMin.
  ///
  /// In tr, this message translates to:
  /// **'Süre (dk)'**
  String get healthTrainingDurationMin;

  /// No description provided for @healthTrainingIntensityLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get healthTrainingIntensityLow;

  /// No description provided for @healthTrainingIntensityModerate.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get healthTrainingIntensityModerate;

  /// No description provided for @healthTrainingIntensityHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get healthTrainingIntensityHigh;

  /// No description provided for @healthTrainingNotes.
  ///
  /// In tr, this message translates to:
  /// **'Notlar'**
  String get healthTrainingNotes;

  /// No description provided for @healthTrainingActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get healthTrainingActive;

  /// No description provided for @healthTrainingCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get healthTrainingCancel;

  /// No description provided for @healthTrainingSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get healthTrainingSave;

  /// No description provided for @healthTrainingUnnamed.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz'**
  String get healthTrainingUnnamed;

  /// No description provided for @healthTrainingPerWeekShort.
  ///
  /// In tr, this message translates to:
  /// **'x/hafta'**
  String get healthTrainingPerWeekShort;

  /// No description provided for @healthTrainingMinutesShort.
  ///
  /// In tr, this message translates to:
  /// **'dk'**
  String get healthTrainingMinutesShort;

  /// No description provided for @healthNutritionEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz beslenme planı yok. İlkini ekleyerek başla.'**
  String get healthNutritionEmpty;

  /// No description provided for @healthNutritionAddPlan.
  ///
  /// In tr, this message translates to:
  /// **'Plan ekle'**
  String get healthNutritionAddPlan;

  /// No description provided for @healthNutritionNewPlan.
  ///
  /// In tr, this message translates to:
  /// **'Yeni plan'**
  String get healthNutritionNewPlan;

  /// No description provided for @healthNutritionEditPlan.
  ///
  /// In tr, this message translates to:
  /// **'Planı düzenle'**
  String get healthNutritionEditPlan;

  /// No description provided for @healthNutritionPlanName.
  ///
  /// In tr, this message translates to:
  /// **'Plan adı'**
  String get healthNutritionPlanName;

  /// No description provided for @healthNutritionTypeDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get healthNutritionTypeDaily;

  /// No description provided for @healthNutritionTypeWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get healthNutritionTypeWeekly;

  /// No description provided for @healthNutritionTargetCalories.
  ///
  /// In tr, this message translates to:
  /// **'Hedef kalori'**
  String get healthNutritionTargetCalories;

  /// No description provided for @healthNutritionProteinG.
  ///
  /// In tr, this message translates to:
  /// **'Protein (g)'**
  String get healthNutritionProteinG;

  /// No description provided for @healthNutritionCarbsG.
  ///
  /// In tr, this message translates to:
  /// **'Karbonhidrat (g)'**
  String get healthNutritionCarbsG;

  /// No description provided for @healthNutritionFatsG.
  ///
  /// In tr, this message translates to:
  /// **'Yağ (g)'**
  String get healthNutritionFatsG;

  /// No description provided for @healthNutritionMealsPerDay.
  ///
  /// In tr, this message translates to:
  /// **'Günlük öğün'**
  String get healthNutritionMealsPerDay;

  /// No description provided for @healthNutritionMealsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} öğün'**
  String healthNutritionMealsCount(int count);

  /// No description provided for @healthNutritionNotes.
  ///
  /// In tr, this message translates to:
  /// **'Notlar'**
  String get healthNutritionNotes;

  /// No description provided for @healthNutritionActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get healthNutritionActive;

  /// No description provided for @healthNutritionCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get healthNutritionCancel;

  /// No description provided for @healthNutritionSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get healthNutritionSave;

  /// No description provided for @healthNutritionUnnamed.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz'**
  String get healthNutritionUnnamed;

  /// No description provided for @healthNutritionKcalShort.
  ///
  /// In tr, this message translates to:
  /// **'kcal'**
  String get healthNutritionKcalShort;

  /// No description provided for @healthMedsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ilaç veya takviye yok. İlkini ekleyerek başla.'**
  String get healthMedsEmpty;

  /// No description provided for @healthMedsAddItem.
  ///
  /// In tr, this message translates to:
  /// **'İlaç / takviye ekle'**
  String get healthMedsAddItem;

  /// No description provided for @healthMedsNewItem.
  ///
  /// In tr, this message translates to:
  /// **'Yeni öğe'**
  String get healthMedsNewItem;

  /// No description provided for @healthMedsEditItem.
  ///
  /// In tr, this message translates to:
  /// **'Öğeyi düzenle'**
  String get healthMedsEditItem;

  /// No description provided for @healthMedsName.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get healthMedsName;

  /// No description provided for @healthMedsTypeMedication.
  ///
  /// In tr, this message translates to:
  /// **'İlaç'**
  String get healthMedsTypeMedication;

  /// No description provided for @healthMedsTypeSupplement.
  ///
  /// In tr, this message translates to:
  /// **'Takviye'**
  String get healthMedsTypeSupplement;

  /// No description provided for @healthMedsDose.
  ///
  /// In tr, this message translates to:
  /// **'Doz'**
  String get healthMedsDose;

  /// No description provided for @healthMedsFrequencyDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get healthMedsFrequencyDaily;

  /// No description provided for @healthMedsFrequencyWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get healthMedsFrequencyWeekly;

  /// No description provided for @healthMedsNotes.
  ///
  /// In tr, this message translates to:
  /// **'Notlar'**
  String get healthMedsNotes;

  /// No description provided for @healthMedsActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get healthMedsActive;

  /// No description provided for @healthMedsCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get healthMedsCancel;

  /// No description provided for @healthMedsSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get healthMedsSave;

  /// No description provided for @healthMedsUnnamed.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz'**
  String get healthMedsUnnamed;

  /// No description provided for @healthRoutineEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz rutin yok. İlkini ekleyerek başla.'**
  String get healthRoutineEmpty;

  /// No description provided for @healthRoutineAddRoutine.
  ///
  /// In tr, this message translates to:
  /// **'Rutin ekle'**
  String get healthRoutineAddRoutine;

  /// No description provided for @healthRoutineNewRoutine.
  ///
  /// In tr, this message translates to:
  /// **'Yeni rutin'**
  String get healthRoutineNewRoutine;

  /// No description provided for @healthRoutineEditRoutine.
  ///
  /// In tr, this message translates to:
  /// **'Rutini düzenle'**
  String get healthRoutineEditRoutine;

  /// No description provided for @healthRoutineName.
  ///
  /// In tr, this message translates to:
  /// **'Rutin adı'**
  String get healthRoutineName;

  /// No description provided for @healthRoutineTypeDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get healthRoutineTypeDaily;

  /// No description provided for @healthRoutineTypeWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get healthRoutineTypeWeekly;

  /// No description provided for @healthRoutineCategoryHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get healthRoutineCategoryHealth;

  /// No description provided for @healthRoutineCategoryMindset.
  ///
  /// In tr, this message translates to:
  /// **'Zihniyet'**
  String get healthRoutineCategoryMindset;

  /// No description provided for @healthRoutineCategoryMobility.
  ///
  /// In tr, this message translates to:
  /// **'Mobilite'**
  String get healthRoutineCategoryMobility;

  /// No description provided for @healthRoutineCategoryRecovery.
  ///
  /// In tr, this message translates to:
  /// **'Toparlanma'**
  String get healthRoutineCategoryRecovery;

  /// No description provided for @healthRoutineNotes.
  ///
  /// In tr, this message translates to:
  /// **'Notlar'**
  String get healthRoutineNotes;

  /// No description provided for @healthRoutineReminder.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatıcı'**
  String get healthRoutineReminder;

  /// No description provided for @healthRoutineActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get healthRoutineActive;

  /// No description provided for @healthRoutineCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get healthRoutineCancel;

  /// No description provided for @healthRoutineSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get healthRoutineSave;

  /// No description provided for @healthRoutineUnnamed.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz'**
  String get healthRoutineUnnamed;

  /// No description provided for @healthRecoveryScreenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toparlanma Merkezi'**
  String get healthRecoveryScreenTitle;

  /// No description provided for @healthRecoveryLogTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Uyku verisi gir'**
  String get healthRecoveryLogTooltip;

  /// No description provided for @healthRecoveryAasmDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Uyku puanlaması AASM önerilerine dayanır. HRV ve Dinlenme Kalp Atışı evrensel eşikler yerine kişisel referans eğilimlerini kullanır.'**
  String get healthRecoveryAasmDisclaimer;

  /// No description provided for @healthRecoveryEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz toparlanma verisi yok. Toparlanma içgörülerini görmek için uyku, HRV veya kalp atışı verisi kaydet.'**
  String get healthRecoveryEmpty;

  /// No description provided for @healthRecoveryEmptyCta.
  ///
  /// In tr, this message translates to:
  /// **'Uyku verisi gir'**
  String get healthRecoveryEmptyCta;

  /// No description provided for @healthRecoverySleepError.
  ///
  /// In tr, this message translates to:
  /// **'Uyku verisi yüklenemedi'**
  String get healthRecoverySleepError;

  /// No description provided for @healthRecoverySleepDurationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Süresi'**
  String get healthRecoverySleepDurationTitle;

  /// No description provided for @healthRecoverySevenDayAvg.
  ///
  /// In tr, this message translates to:
  /// **'7 günlük ort.: {hours}sa'**
  String healthRecoverySevenDayAvg(String hours);

  /// No description provided for @healthRecoveryMeetsAasm.
  ///
  /// In tr, this message translates to:
  /// **'AASM\'yi karşılıyor'**
  String get healthRecoveryMeetsAasm;

  /// No description provided for @healthRecoveryBelowAasm.
  ///
  /// In tr, this message translates to:
  /// **'AASM altında (7sa+)'**
  String get healthRecoveryBelowAasm;

  /// No description provided for @healthRecoverySleepDebtTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Borcu (7 gün)'**
  String get healthRecoverySleepDebtTitle;

  /// No description provided for @healthRecoverySleepDebtValue.
  ///
  /// In tr, this message translates to:
  /// **'AASM hedefinin {hours} saat altında'**
  String healthRecoverySleepDebtValue(String hours);

  /// No description provided for @healthRecoveryHrvTitle.
  ///
  /// In tr, this message translates to:
  /// **'HRV (RMSSD) Referansı'**
  String get healthRecoveryHrvTitle;

  /// No description provided for @healthRecoveryHrvNote.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel 21 günlük referans. Evrensel eşik uygulanmaz.'**
  String get healthRecoveryHrvNote;

  /// No description provided for @healthRecoveryRhrTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme Kalp Atışı Referansı'**
  String get healthRecoveryRhrTitle;

  /// No description provided for @healthRecoveryRhrNote.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel referansın üzerindeki yüksek dinlenme kalp atışı eksik toparlanmaya işaret edebilir.'**
  String get healthRecoveryRhrNote;

  /// No description provided for @healthRecoveryUnitMs.
  ///
  /// In tr, this message translates to:
  /// **'ms'**
  String get healthRecoveryUnitMs;

  /// No description provided for @healthRecoveryUnitBpm.
  ///
  /// In tr, this message translates to:
  /// **'bpm'**
  String get healthRecoveryUnitBpm;

  /// No description provided for @healthRecoveryCurrentValue.
  ///
  /// In tr, this message translates to:
  /// **'Şu an: {value} {unit}'**
  String healthRecoveryCurrentValue(String value, String unit);

  /// No description provided for @healthRecoveryBaselineValue.
  ///
  /// In tr, this message translates to:
  /// **'Referans: {value} {unit}'**
  String healthRecoveryBaselineValue(String value, String unit);

  /// No description provided for @healthRecoveryReadinessTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlık Puanı'**
  String get healthRecoveryReadinessTitle;

  /// No description provided for @healthStressScreenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Stres & Zihin'**
  String get healthStressScreenTitle;

  /// No description provided for @healthStressLogTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Stres verisi gir'**
  String get healthStressLogTooltip;

  /// No description provided for @healthStressPss10Title.
  ///
  /// In tr, this message translates to:
  /// **'PSS-10 Stres Değerlendirmesi'**
  String get healthStressPss10Title;

  /// No description provided for @healthStressPss10LatestScore.
  ///
  /// In tr, this message translates to:
  /// **'Son Puan: {score}/40'**
  String healthStressPss10LatestScore(int score);

  /// No description provided for @healthStressPss10InterpretLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük algılanan stres'**
  String get healthStressPss10InterpretLow;

  /// No description provided for @healthStressPss10InterpretModerate.
  ///
  /// In tr, this message translates to:
  /// **'Orta algılanan stres'**
  String get healthStressPss10InterpretModerate;

  /// No description provided for @healthStressPss10InterpretHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek algılanan stres'**
  String get healthStressPss10InterpretHigh;

  /// No description provided for @healthStressPss10Completed.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı: {date}'**
  String healthStressPss10Completed(String date);

  /// No description provided for @healthStressPss10NotTaken.
  ///
  /// In tr, this message translates to:
  /// **'Henüz PSS-10 değerlendirmesi yapılmadı. Doğru stres puanlaması için tamamlayın.'**
  String get healthStressPss10NotTaken;

  /// No description provided for @healthStressPss10Retake.
  ///
  /// In tr, this message translates to:
  /// **'PSS-10\'u Tekrar Yap'**
  String get healthStressPss10Retake;

  /// No description provided for @healthStressPss10Take.
  ///
  /// In tr, this message translates to:
  /// **'PSS-10\'u Yap'**
  String get healthStressPss10Take;

  /// No description provided for @healthStressPss10Citation.
  ///
  /// In tr, this message translates to:
  /// **'PSS-10: Doğrulanmış 10 maddelik algılanan stres ölçeği (Cohen ve diğ., 1983)'**
  String get healthStressPss10Citation;

  /// No description provided for @healthStressDailyLogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Stres Kaydı'**
  String get healthStressDailyLogTitle;

  /// No description provided for @healthStressDailySummary.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta: {count} kayıt, {average}'**
  String healthStressDailySummary(int count, String average);

  /// No description provided for @healthStressDailyHint.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı günlük giriş (0-10). PSS-10 yoksa kullanılır.'**
  String get healthStressDailyHint;

  /// No description provided for @healthStressLogToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü Stresi Kaydet'**
  String get healthStressLogToday;

  /// No description provided for @healthStressBreathworkTitle.
  ///
  /// In tr, this message translates to:
  /// **'Nefes Çalışması & Meditasyon'**
  String get healthStressBreathworkTitle;

  /// No description provided for @healthStressBreathworkSessions.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta {count} seans'**
  String healthStressBreathworkSessions(int count);

  /// No description provided for @healthStressBreathworkNote.
  ///
  /// In tr, this message translates to:
  /// **'Davranışsal değiştirici: stres puanına en fazla +5 ekler (üst sınır)'**
  String get healthStressBreathworkNote;

  /// No description provided for @healthStressMoodTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ruh Hali & Bilişsel'**
  String get healthStressMoodTitle;

  /// No description provided for @healthStressMoodEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde ruh hali kaydı yok. Ruh halini Bugün ekranından kaydet.'**
  String get healthStressMoodEmpty;

  /// No description provided for @healthStressMoodSummaryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ruh Hali Özeti'**
  String get healthStressMoodSummaryTitle;

  /// No description provided for @healthStressMoodCount.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde {count} ruh hali kaydı'**
  String healthStressMoodCount(int count);

  /// No description provided for @healthStressCorrelationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Korelasyon İçgörüleri'**
  String get healthStressCorrelationTitle;

  /// No description provided for @healthStressCorrelationEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Yeterli veri olduğunda Stres / Uyku / HRV korelasyonları burada görünecek.'**
  String get healthStressCorrelationEmpty;

  /// No description provided for @healthStressCorrelationNote.
  ///
  /// In tr, this message translates to:
  /// **'Korelasyon nedensellik anlamına gelmez. Bunlar yalnızca gözlemsel örüntülerdir.'**
  String get healthStressCorrelationNote;

  /// No description provided for @healthPss10ResultTitle.
  ///
  /// In tr, this message translates to:
  /// **'PSS-10 Puanın'**
  String get healthPss10ResultTitle;

  /// No description provided for @healthPss10InterpretLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük algılanan stres'**
  String get healthPss10InterpretLow;

  /// No description provided for @healthPss10InterpretModerate.
  ///
  /// In tr, this message translates to:
  /// **'Orta algılanan stres'**
  String get healthPss10InterpretModerate;

  /// No description provided for @healthPss10InterpretHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek algılanan stres'**
  String get healthPss10InterpretHigh;

  /// No description provided for @healthPss10ResultDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Bu puan geçen aydaki algılanan stresini yansıtır. Klinik bir tanı değildir. Belirgin stres yaşıyorsan bir sağlık uzmanına başvurmayı düşün.'**
  String get healthPss10ResultDisclaimer;

  /// No description provided for @healthPss10Done.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get healthPss10Done;

  /// No description provided for @healthPss10Reference.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.'**
  String get healthPss10Reference;

  /// No description provided for @healthPss10Heading.
  ///
  /// In tr, this message translates to:
  /// **'Algılanan Stres Ölçeği (PSS-10)'**
  String get healthPss10Heading;

  /// No description provided for @healthPss10Instructions.
  ///
  /// In tr, this message translates to:
  /// **'Her soru için, son bir ayda ne sıklıkla belirli bir şekilde hissettiğini veya düşündüğünü seç.'**
  String get healthPss10Instructions;

  /// No description provided for @healthPss10ReverseScored.
  ///
  /// In tr, this message translates to:
  /// **'(ters puanlanır)'**
  String get healthPss10ReverseScored;

  /// No description provided for @healthPss10Submit.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get healthPss10Submit;

  /// No description provided for @healthPss10AnsweredCount.
  ///
  /// In tr, this message translates to:
  /// **'{count}/10 Yanıtlandı'**
  String healthPss10AnsweredCount(int count);

  /// No description provided for @healthPss10OptionNever.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir zaman'**
  String get healthPss10OptionNever;

  /// No description provided for @healthPss10OptionAlmostNever.
  ///
  /// In tr, this message translates to:
  /// **'Neredeyse hiç'**
  String get healthPss10OptionAlmostNever;

  /// No description provided for @healthPss10OptionSometimes.
  ///
  /// In tr, this message translates to:
  /// **'Bazen'**
  String get healthPss10OptionSometimes;

  /// No description provided for @healthPss10OptionFairlyOften.
  ///
  /// In tr, this message translates to:
  /// **'Oldukça sık'**
  String get healthPss10OptionFairlyOften;

  /// No description provided for @healthPss10OptionVeryOften.
  ///
  /// In tr, this message translates to:
  /// **'Çok sık'**
  String get healthPss10OptionVeryOften;

  /// No description provided for @healthPss10Question1.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, beklenmedik bir olay yüzünden ne sıklıkla üzüldün?'**
  String get healthPss10Question1;

  /// No description provided for @healthPss10Question2.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, hayatındaki önemli şeyleri kontrol edemediğini ne sıklıkla hissettin?'**
  String get healthPss10Question2;

  /// No description provided for @healthPss10Question3.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, ne sıklıkla gergin ve stresli hissettin?'**
  String get healthPss10Question3;

  /// No description provided for @healthPss10Question4.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, kişisel sorunlarınla başa çıkma yeteneğine ne sıklıkla güvendin?'**
  String get healthPss10Question4;

  /// No description provided for @healthPss10Question5.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, işlerin yolunda gittiğini ne sıklıkla hissettin?'**
  String get healthPss10Question5;

  /// No description provided for @healthPss10Question6.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, yapman gereken her şeyle başa çıkamadığını ne sıklıkla fark ettin?'**
  String get healthPss10Question6;

  /// No description provided for @healthPss10Question7.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, hayatındaki sinirlilikleri ne sıklıkla kontrol edebildin?'**
  String get healthPss10Question7;

  /// No description provided for @healthPss10Question8.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, işlerin üstesinden geldiğini ne sıklıkla hissettin?'**
  String get healthPss10Question8;

  /// No description provided for @healthPss10Question9.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, kontrolün dışındaki şeyler yüzünden ne sıklıkla öfkelendin?'**
  String get healthPss10Question9;

  /// No description provided for @healthPss10Question10.
  ///
  /// In tr, this message translates to:
  /// **'Son bir ayda, zorlukların üstesinden gelemeyeceğin kadar biriktiğini ne sıklıkla hissettin?'**
  String get healthPss10Question10;

  /// No description provided for @healthTimelineMilestonesHeading.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık Kilometre Taşları'**
  String get healthTimelineMilestonesHeading;

  /// No description provided for @healthTimelineEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kilometre taşı yok. Sağlık zaman çizelgeni oluşturmak için takibe devam et.'**
  String get healthTimelineEmpty;

  /// No description provided for @healthTimelineLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Zaman çizelgesi yüklenemedi'**
  String get healthTimelineLoadError;

  /// No description provided for @healthTimelinePreventiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önleyici Taramalar'**
  String get healthTimelinePreventiveTitle;

  /// No description provided for @healthTimelineDueOverdue.
  ///
  /// In tr, this message translates to:
  /// **'Zamanı Gelen / Gecikmiş'**
  String get healthTimelineDueOverdue;

  /// No description provided for @healthTimelineUpcoming.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan'**
  String get healthTimelineUpcoming;

  /// No description provided for @healthTimelinePreventiveDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Genel sağlık farkındalığı hatırlatmaları. Kişiselleştirilmiş öneriler için sağlık uzmanına danış.'**
  String get healthTimelinePreventiveDisclaimer;

  /// No description provided for @healthAnalyticsCorrelationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Korelasyon Matrisi'**
  String get healthAnalyticsCorrelationTitle;

  /// No description provided for @healthAnalyticsNeedsMoreData.
  ///
  /// In tr, this message translates to:
  /// **'Analiz için en az birkaç hafta veri gerekir'**
  String get healthAnalyticsNeedsMoreData;

  /// No description provided for @healthAnalyticsPerformanceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Performans Analizi'**
  String get healthAnalyticsPerformanceTitle;

  /// No description provided for @healthAnalyticsNoPerformanceIssues.
  ///
  /// In tr, this message translates to:
  /// **'Performans sorunu tespit edilmedi'**
  String get healthAnalyticsNoPerformanceIssues;

  /// No description provided for @healthAnalyticsDeficiencyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eksiklik Tespiti'**
  String get healthAnalyticsDeficiencyTitle;

  /// No description provided for @healthAnalyticsNoDeficiencies.
  ///
  /// In tr, this message translates to:
  /// **'Eksiklik tespit edilmedi'**
  String get healthAnalyticsNoDeficiencies;

  /// No description provided for @healthAnalyticsInjuryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sakatlanma Tahmini'**
  String get healthAnalyticsInjuryTitle;

  /// No description provided for @healthAnalyticsLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Veriler yüklenemedi'**
  String get healthAnalyticsLoadError;

  /// No description provided for @healthFitnessLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Veriler yüklenemedi'**
  String get healthFitnessLoadError;

  /// No description provided for @educationAnalyticsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz çalışma kaydın yok. Ders ve oturum ekledikçe analizlerin burada belirir.'**
  String get educationAnalyticsEmpty;

  /// No description provided for @educationAnalyticsNoSubjects.
  ///
  /// In tr, this message translates to:
  /// **'Bu aralıkta kayıtlı çalışma yok.'**
  String get educationAnalyticsNoSubjects;

  /// No description provided for @educationAnalyticsError.
  ///
  /// In tr, this message translates to:
  /// **'Analizler yüklenemedi.'**
  String get educationAnalyticsError;

  /// No description provided for @educationAnalyticsUnitHours.
  ///
  /// In tr, this message translates to:
  /// **'sa'**
  String get educationAnalyticsUnitHours;

  /// No description provided for @educationAnalyticsUnitDays.
  ///
  /// In tr, this message translates to:
  /// **'gün'**
  String get educationAnalyticsUnitDays;

  /// No description provided for @trackersTitle.
  ///
  /// In tr, this message translates to:
  /// **'İzleyiciler'**
  String get trackersTitle;

  /// No description provided for @trackersAddTooltip.
  ///
  /// In tr, this message translates to:
  /// **'İzleyici ekle'**
  String get trackersAddTooltip;

  /// No description provided for @trackersSegmentActive.
  ///
  /// In tr, this message translates to:
  /// **'Etkin'**
  String get trackersSegmentActive;

  /// No description provided for @trackersSegmentArchived.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş'**
  String get trackersSegmentArchived;

  /// No description provided for @trackersEmptyActive.
  ///
  /// In tr, this message translates to:
  /// **'Henüz izleyici yok.'**
  String get trackersEmptyActive;

  /// No description provided for @trackersEmptyArchived.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş izleyici yok.'**
  String get trackersEmptyArchived;

  /// No description provided for @trackersMenuEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get trackersMenuEdit;

  /// No description provided for @trackersMenuPin.
  ///
  /// In tr, this message translates to:
  /// **'Sabitle'**
  String get trackersMenuPin;

  /// No description provided for @trackersMenuUnpin.
  ///
  /// In tr, this message translates to:
  /// **'Sabitlemeyi kaldır'**
  String get trackersMenuUnpin;

  /// No description provided for @trackersMenuMoveUp.
  ///
  /// In tr, this message translates to:
  /// **'Sabitleneni yukarı taşı'**
  String get trackersMenuMoveUp;

  /// No description provided for @trackersMenuMoveDown.
  ///
  /// In tr, this message translates to:
  /// **'Sabitleneni aşağı taşı'**
  String get trackersMenuMoveDown;

  /// No description provided for @trackersMenuArchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşivle'**
  String get trackersMenuArchive;

  /// No description provided for @trackersMenuUnarchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşivden çıkar'**
  String get trackersMenuUnarchive;

  /// No description provided for @trackersMaxPinned.
  ///
  /// In tr, this message translates to:
  /// **'En fazla 6 sabitlenebilir'**
  String get trackersMaxPinned;

  /// No description provided for @trackersInvalidTarget.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz hedef değeri'**
  String get trackersInvalidTarget;

  /// No description provided for @trackersSheetNewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni İzleyici'**
  String get trackersSheetNewTitle;

  /// No description provided for @trackersSheetEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'İzleyiciyi Düzenle'**
  String get trackersSheetEditTitle;

  /// No description provided for @trackersFieldTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get trackersFieldTitle;

  /// No description provided for @trackersFieldValueType.
  ///
  /// In tr, this message translates to:
  /// **'Değer türü'**
  String get trackersFieldValueType;

  /// No description provided for @trackersFieldUnit.
  ///
  /// In tr, this message translates to:
  /// **'Birim (isteğe bağlı)'**
  String get trackersFieldUnit;

  /// No description provided for @trackersFieldEnableTarget.
  ///
  /// In tr, this message translates to:
  /// **'Hedefi etkinleştir'**
  String get trackersFieldEnableTarget;

  /// No description provided for @trackersFieldTargetValue.
  ///
  /// In tr, this message translates to:
  /// **'Hedef değeri'**
  String get trackersFieldTargetValue;

  /// No description provided for @trackersFieldTargetDirection.
  ///
  /// In tr, this message translates to:
  /// **'Hedef yönü'**
  String get trackersFieldTargetDirection;

  /// No description provided for @trackersFieldAggregation.
  ///
  /// In tr, this message translates to:
  /// **'Toplama'**
  String get trackersFieldAggregation;

  /// No description provided for @trackersFieldScaleMin.
  ///
  /// In tr, this message translates to:
  /// **'Ölçek min'**
  String get trackersFieldScaleMin;

  /// No description provided for @trackersFieldScaleMax.
  ///
  /// In tr, this message translates to:
  /// **'Ölçek maks'**
  String get trackersFieldScaleMax;

  /// No description provided for @trackersFieldIcon.
  ///
  /// In tr, this message translates to:
  /// **'Simge'**
  String get trackersFieldIcon;

  /// No description provided for @trackersFieldColor.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get trackersFieldColor;

  /// No description provided for @trackersDirectionAtLeast.
  ///
  /// In tr, this message translates to:
  /// **'En az'**
  String get trackersDirectionAtLeast;

  /// No description provided for @trackersDirectionAtMost.
  ///
  /// In tr, this message translates to:
  /// **'En fazla'**
  String get trackersDirectionAtMost;

  /// No description provided for @trackersDirectionExact.
  ///
  /// In tr, this message translates to:
  /// **'Tam olarak'**
  String get trackersDirectionExact;

  /// No description provided for @trackersAggregationSum.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get trackersAggregationSum;

  /// No description provided for @trackersAggregationAverage.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama'**
  String get trackersAggregationAverage;

  /// No description provided for @trackersAggregationLast.
  ///
  /// In tr, this message translates to:
  /// **'Son'**
  String get trackersAggregationLast;

  /// No description provided for @trackersButtonCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get trackersButtonCancel;

  /// No description provided for @trackersButtonSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get trackersButtonSave;

  /// No description provided for @trackersTypeBoolean.
  ///
  /// In tr, this message translates to:
  /// **'Evet/Hayır'**
  String get trackersTypeBoolean;

  /// No description provided for @trackersTypeText.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get trackersTypeText;

  /// No description provided for @trackersTypeScale.
  ///
  /// In tr, this message translates to:
  /// **'Ölçek'**
  String get trackersTypeScale;

  /// No description provided for @trackersTypeNumeric.
  ///
  /// In tr, this message translates to:
  /// **'Sayısal'**
  String get trackersTypeNumeric;

  /// No description provided for @trackersTypeNumericWithUnit.
  ///
  /// In tr, this message translates to:
  /// **'Sayısal ({unit})'**
  String trackersTypeNumericWithUnit(String unit);

  /// No description provided for @trackersIconFitness.
  ///
  /// In tr, this message translates to:
  /// **'Fitness'**
  String get trackersIconFitness;

  /// No description provided for @trackersIconFood.
  ///
  /// In tr, this message translates to:
  /// **'Yemek'**
  String get trackersIconFood;

  /// No description provided for @trackersIconMoney.
  ///
  /// In tr, this message translates to:
  /// **'Para'**
  String get trackersIconMoney;

  /// No description provided for @trackersIconRead.
  ///
  /// In tr, this message translates to:
  /// **'Okuma'**
  String get trackersIconRead;

  /// No description provided for @trackersIconMood.
  ///
  /// In tr, this message translates to:
  /// **'Ruh hâli'**
  String get trackersIconMood;

  /// No description provided for @trackersIconWater.
  ///
  /// In tr, this message translates to:
  /// **'Su'**
  String get trackersIconWater;

  /// No description provided for @trackersIconSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get trackersIconSleep;

  /// No description provided for @trackersIconCheck.
  ///
  /// In tr, this message translates to:
  /// **'Onay'**
  String get trackersIconCheck;

  /// No description provided for @trackersColorDefault.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan'**
  String get trackersColorDefault;

  /// No description provided for @trackersColorBlue.
  ///
  /// In tr, this message translates to:
  /// **'Mavi'**
  String get trackersColorBlue;

  /// No description provided for @trackersColorGreen.
  ///
  /// In tr, this message translates to:
  /// **'Yeşil'**
  String get trackersColorGreen;

  /// No description provided for @trackersColorOrange.
  ///
  /// In tr, this message translates to:
  /// **'Turuncu'**
  String get trackersColorOrange;

  /// No description provided for @trackersColorPurple.
  ///
  /// In tr, this message translates to:
  /// **'Mor'**
  String get trackersColorPurple;

  /// No description provided for @trackersColorPink.
  ///
  /// In tr, this message translates to:
  /// **'Pembe'**
  String get trackersColorPink;

  /// No description provided for @trackerDetailTitle.
  ///
  /// In tr, this message translates to:
  /// **'İzleyici'**
  String get trackerDetailTitle;

  /// No description provided for @trackerDetailNotFound.
  ///
  /// In tr, this message translates to:
  /// **'İzleyici bulunamadı'**
  String get trackerDetailNotFound;

  /// No description provided for @trackerDetailAddEntryTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ekle'**
  String get trackerDetailAddEntryTooltip;

  /// No description provided for @trackerDetailEmptyEntries.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıt yok.'**
  String get trackerDetailEmptyEntries;

  /// No description provided for @trackerDetailMenuEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get trackerDetailMenuEdit;

  /// No description provided for @trackerDetailMenuDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get trackerDetailMenuDelete;

  /// No description provided for @trackerDetailDeleteDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt silinsin mi?'**
  String get trackerDetailDeleteDialogTitle;

  /// No description provided for @trackerDetailDeleteDialogBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu, kaydı izleyicinizden kaldıracak.'**
  String get trackerDetailDeleteDialogBody;

  /// No description provided for @trackerDetailButtonCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get trackerDetailButtonCancel;

  /// No description provided for @trackerDetailButtonDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get trackerDetailButtonDelete;

  /// No description provided for @trackerDetailButtonSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get trackerDetailButtonSave;

  /// No description provided for @trackerDetailEntrySheetNewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Kayıt'**
  String get trackerDetailEntrySheetNewTitle;

  /// No description provided for @trackerDetailEntrySheetEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı Düzenle'**
  String get trackerDetailEntrySheetEditTitle;

  /// No description provided for @trackerDetailPickDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get trackerDetailPickDate;

  /// No description provided for @trackerDetailPickTime.
  ///
  /// In tr, this message translates to:
  /// **'Saat seç'**
  String get trackerDetailPickTime;

  /// No description provided for @trackerDetailEntryDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get trackerDetailEntryDone;

  /// No description provided for @trackerDetailEntryValueWithUnit.
  ///
  /// In tr, this message translates to:
  /// **'Değer ({unit})'**
  String trackerDetailEntryValueWithUnit(String unit);

  /// No description provided for @trackerDetailEntryFieldText.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get trackerDetailEntryFieldText;

  /// No description provided for @trackerDetailEntryFieldValue.
  ///
  /// In tr, this message translates to:
  /// **'Değer'**
  String get trackerDetailEntryFieldValue;

  /// No description provided for @trackerDetailEntryFieldValueWithUnit.
  ///
  /// In tr, this message translates to:
  /// **'Değer ({unit})'**
  String trackerDetailEntryFieldValueWithUnit(String unit);

  /// No description provided for @trackerDetailEntryFieldNote.
  ///
  /// In tr, this message translates to:
  /// **'Not (isteğe bağlı)'**
  String get trackerDetailEntryFieldNote;

  /// No description provided for @trackerDetailValueDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get trackerDetailValueDone;

  /// No description provided for @trackerDetailValueNotDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanmadı'**
  String get trackerDetailValueNotDone;

  /// No description provided for @trackerDetailValueText.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get trackerDetailValueText;

  /// No description provided for @trackerDetailTypeBoolean.
  ///
  /// In tr, this message translates to:
  /// **'Evet/Hayır'**
  String get trackerDetailTypeBoolean;

  /// No description provided for @trackerDetailTypeText.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get trackerDetailTypeText;

  /// No description provided for @trackerDetailTypeScale.
  ///
  /// In tr, this message translates to:
  /// **'Ölçek'**
  String get trackerDetailTypeScale;

  /// No description provided for @trackerDetailTypeNumeric.
  ///
  /// In tr, this message translates to:
  /// **'Sayısal'**
  String get trackerDetailTypeNumeric;

  /// No description provided for @trackerDetailTypeNumericWithUnit.
  ///
  /// In tr, this message translates to:
  /// **'Sayısal ({unit})'**
  String trackerDetailTypeNumericWithUnit(String unit);

  /// No description provided for @archiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv Merkezi'**
  String get archiveTitle;

  /// No description provided for @archiveActionCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get archiveActionCancel;

  /// No description provided for @archiveActionSelect.
  ///
  /// In tr, this message translates to:
  /// **'Seç'**
  String get archiveActionSelect;

  /// No description provided for @archiveSearchLabel.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş kategorilerde ara'**
  String get archiveSearchLabel;

  /// No description provided for @archiveEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş kategori yok'**
  String get archiveEmptyTitle;

  /// No description provided for @archiveEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş kategoriler burada görünecek.'**
  String get archiveEmptyMessage;

  /// No description provided for @archiveArchivedOn.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenme: {date}'**
  String archiveArchivedOn(String date);

  /// No description provided for @archiveMenuUnarchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşivden çıkar'**
  String get archiveMenuUnarchive;

  /// No description provided for @archiveMenuDeletePermanently.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı Olarak Sil'**
  String get archiveMenuDeletePermanently;

  /// No description provided for @archiveSelectedCount.
  ///
  /// In tr, this message translates to:
  /// **'Seçili: {count}'**
  String archiveSelectedCount(int count);

  /// No description provided for @archiveBulkDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get archiveBulkDelete;

  /// No description provided for @archiveBulkUnarchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşivden çıkar ({count})'**
  String archiveBulkUnarchive(int count);

  /// No description provided for @archiveUnarchiveOneTitle.
  ///
  /// In tr, this message translates to:
  /// **'\"{title}\" arşivden çıkarılsın mı?'**
  String archiveUnarchiveOneTitle(String title);

  /// No description provided for @archiveUnarchiveManyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Seçili kategoriler arşivden çıkarılsın mı?'**
  String get archiveUnarchiveManyTitle;

  /// No description provided for @archiveDialogCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get archiveDialogCancel;

  /// No description provided for @archiveDialogUnarchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşivden çıkar'**
  String get archiveDialogUnarchive;

  /// No description provided for @archiveDialogDeletePermanently.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı Olarak Sil'**
  String get archiveDialogDeletePermanently;

  /// No description provided for @archiveDeleteOneTitle.
  ///
  /// In tr, this message translates to:
  /// **'\"{title}\" kalıcı olarak silinsin mi?'**
  String archiveDeleteOneTitle(String title);

  /// No description provided for @archiveDeleteOneBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz. Bu izleyiciye ait tüm kayıtlar kalıcı olarak silinecek.'**
  String get archiveDeleteOneBody;

  /// No description provided for @archiveDeleteManyTitle.
  ///
  /// In tr, this message translates to:
  /// **'{count} kategori kalıcı olarak silinsin mi?'**
  String archiveDeleteManyTitle(int count);

  /// No description provided for @archiveDeleteManyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz. Bu izleyicilere ait tüm kayıtlar kalıcı olarak silinecek.'**
  String get archiveDeleteManyBody;

  /// No description provided for @archiveSnackRestored.
  ///
  /// In tr, this message translates to:
  /// **'Geri yüklendi'**
  String get archiveSnackRestored;

  /// No description provided for @archiveSnackDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı olarak silindi'**
  String get archiveSnackDeleted;

  /// No description provided for @archiveSnackDeletedMany.
  ///
  /// In tr, this message translates to:
  /// **'{count} kategori kalıcı olarak silindi'**
  String archiveSnackDeletedMany(int count);

  /// No description provided for @archiveDateToday.
  ///
  /// In tr, this message translates to:
  /// **'bugün'**
  String get archiveDateToday;

  /// No description provided for @archiveDateYesterday.
  ///
  /// In tr, this message translates to:
  /// **'dün'**
  String get archiveDateYesterday;

  /// No description provided for @archiveDateDaysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün önce'**
  String archiveDateDaysAgo(int count);

  /// No description provided for @archiveDateOn.
  ///
  /// In tr, this message translates to:
  /// **'{day}.{month}.{year}'**
  String archiveDateOn(int year, int month, int day);

  /// No description provided for @exportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dışa Aktar'**
  String get exportTitle;

  /// No description provided for @exportSectionFormat.
  ///
  /// In tr, this message translates to:
  /// **'Biçim'**
  String get exportSectionFormat;

  /// No description provided for @exportSectionCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get exportSectionCategory;

  /// No description provided for @exportSectionDateRange.
  ///
  /// In tr, this message translates to:
  /// **'Tarih aralığı'**
  String get exportSectionDateRange;

  /// No description provided for @exportSectionPreview.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get exportSectionPreview;

  /// No description provided for @exportAllCategories.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kategoriler'**
  String get exportAllCategories;

  /// No description provided for @exportCategoryArchivedSuffix.
  ///
  /// In tr, this message translates to:
  /// **'{title} (arşivlenmiş)'**
  String exportCategoryArchivedSuffix(String title);

  /// No description provided for @exportFieldCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get exportFieldCategory;

  /// No description provided for @exportIncludeArchived.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş kategorileri dahil et'**
  String get exportIncludeArchived;

  /// No description provided for @exportRangeCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel'**
  String get exportRangeCustom;

  /// No description provided for @exportPreviewWillExport.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılacak: {count} kayıt'**
  String exportPreviewWillExport(int count);

  /// No description provided for @exportPreviewSkipped.
  ///
  /// In tr, this message translates to:
  /// **'Atlanan geçersiz: {count}'**
  String exportPreviewSkipped(int count);

  /// No description provided for @exportPreviewRange.
  ///
  /// In tr, this message translates to:
  /// **'Aralık: {start} → {end}'**
  String exportPreviewRange(String start, String end);

  /// No description provided for @exportPreviewCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori: {label}'**
  String exportPreviewCategory(String label);

  /// No description provided for @exportButtonExport.
  ///
  /// In tr, this message translates to:
  /// **'Dosyaya aktar'**
  String get exportButtonExport;

  /// No description provided for @exportButtonExporting.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılıyor...'**
  String get exportButtonExporting;

  /// No description provided for @exportLastPathTitle.
  ///
  /// In tr, this message translates to:
  /// **'Son dışa aktarma yolu'**
  String get exportLastPathTitle;

  /// No description provided for @exportCopyPath.
  ///
  /// In tr, this message translates to:
  /// **'Yolu kopyala'**
  String get exportCopyPath;

  /// No description provided for @exportSnackPathCopied.
  ///
  /// In tr, this message translates to:
  /// **'Yol kopyalandı'**
  String get exportSnackPathCopied;

  /// No description provided for @exportErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarma başarısız'**
  String get exportErrorTitle;

  /// No description provided for @exportSnackFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarma başarısız'**
  String get exportSnackFailed;

  /// No description provided for @exportSnackDone.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarıldı'**
  String get exportSnackDone;

  /// No description provided for @searchTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get searchTitle;

  /// No description provided for @searchTabEntries.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar ({count})'**
  String searchTabEntries(int count);

  /// No description provided for @searchTabCategories.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler ({count})'**
  String searchTabCategories(int count);

  /// No description provided for @searchLoadingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor'**
  String get searchLoadingTitle;

  /// No description provided for @searchLoadingMessage.
  ///
  /// In tr, this message translates to:
  /// **'Arama hazırlanıyor…'**
  String get searchLoadingMessage;

  /// No description provided for @searchTypeToSearchTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aramak için yazın'**
  String get searchTypeToSearchTitle;

  /// No description provided for @searchEntriesHint.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtları not, değer veya kategoriye göre arayın.'**
  String get searchEntriesHint;

  /// No description provided for @searchCategoriesHint.
  ///
  /// In tr, this message translates to:
  /// **'Kategorileri başlığa göre arayın.'**
  String get searchCategoriesHint;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç yok'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsMessage.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir arama deneyin.'**
  String get searchNoResultsMessage;

  /// No description provided for @searchShowingLatest.
  ///
  /// In tr, this message translates to:
  /// **'En son {count} gösteriliyor (daha fazlası için daraltın)'**
  String searchShowingLatest(int count);

  /// No description provided for @searchFieldLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get searchFieldLabel;

  /// No description provided for @searchFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get searchFilterAll;

  /// No description provided for @searchFilterCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel'**
  String get searchFilterCustom;

  /// No description provided for @searchIncludeArchived.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenenleri dahil et'**
  String get searchIncludeArchived;

  /// No description provided for @searchFieldCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get searchFieldCategory;

  /// No description provided for @searchAllCategories.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kategoriler'**
  String get searchAllCategories;

  /// No description provided for @searchCategoryArchived.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş'**
  String get searchCategoryArchived;

  /// No description provided for @searchCategoryActive.
  ///
  /// In tr, this message translates to:
  /// **'Etkin'**
  String get searchCategoryActive;

  /// No description provided for @searchErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arama yüklenemedi'**
  String get searchErrorTitle;

  /// No description provided for @healthLogsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık Günlükleri'**
  String get healthLogsTitle;

  /// No description provided for @healthLogsLoadingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlükler yükleniyor'**
  String get healthLogsLoadingTitle;

  /// No description provided for @healthLogsLoadingMessage.
  ///
  /// In tr, this message translates to:
  /// **'Son sağlık günlükleri getiriliyor...'**
  String get healthLogsLoadingMessage;

  /// No description provided for @healthLogsErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlükler yüklenemedi'**
  String get healthLogsErrorTitle;

  /// No description provided for @healthLogsRetry.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden dene'**
  String get healthLogsRetry;

  /// No description provided for @healthLogsFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get healthLogsFilterAll;

  /// No description provided for @healthLogsFilterError.
  ///
  /// In tr, this message translates to:
  /// **'Hata'**
  String get healthLogsFilterError;

  /// No description provided for @healthLogsFilterWarn.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı'**
  String get healthLogsFilterWarn;

  /// No description provided for @healthLogsFilterInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi'**
  String get healthLogsFilterInfo;

  /// No description provided for @healthLogsCopy.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get healthLogsCopy;

  /// No description provided for @healthLogsExport.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktar'**
  String get healthLogsExport;

  /// No description provided for @healthLogsClear.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get healthLogsClear;

  /// No description provided for @healthLogsShowingLatest.
  ///
  /// In tr, this message translates to:
  /// **'En son {count} gösteriliyor'**
  String healthLogsShowingLatest(int count);

  /// No description provided for @healthLogsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz günlük yok'**
  String get healthLogsEmptyTitle;

  /// No description provided for @healthLogsEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık günlükleri burada görünecek.'**
  String get healthLogsEmptyMessage;

  /// No description provided for @healthLogsEmptyFilterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu filtre için günlük yok'**
  String get healthLogsEmptyFilterTitle;

  /// No description provided for @healthLogsEmptyFilterMessage.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir filtre deneyin.'**
  String get healthLogsEmptyFilterMessage;

  /// No description provided for @healthLogsSnackCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalandı'**
  String get healthLogsSnackCopied;

  /// No description provided for @healthLogsExportUnsupported.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarma henüz desteklenmiyor'**
  String get healthLogsExportUnsupported;

  /// No description provided for @healthLogsExportedTo.
  ///
  /// In tr, this message translates to:
  /// **'Şuraya aktarıldı: {path}'**
  String healthLogsExportedTo(String path);

  /// No description provided for @healthLogsExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarma başarısız'**
  String get healthLogsExportFailed;

  /// No description provided for @healthLogsClearDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm sağlık günlükleri temizlensin mi?'**
  String get healthLogsClearDialogTitle;

  /// No description provided for @healthLogsClearDialogBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu, tüm günlükleri kalıcı olarak kaldıracak.'**
  String get healthLogsClearDialogBody;

  /// No description provided for @healthLogsDialogCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get healthLogsDialogCancel;

  /// No description provided for @healthLogsDialogClear.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get healthLogsDialogClear;

  /// No description provided for @healthLogsSnackCleared.
  ///
  /// In tr, this message translates to:
  /// **'Günlükler temizlendi'**
  String get healthLogsSnackCleared;

  /// No description provided for @calendarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv'**
  String get calendarTitle;

  /// No description provided for @calendarEmptyDay.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün için kayıt yok.'**
  String get calendarEmptyDay;

  /// No description provided for @calendarUnknownLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen'**
  String get calendarUnknownLabel;

  /// No description provided for @calendarKcal.
  ///
  /// In tr, this message translates to:
  /// **'{calories} kcal'**
  String calendarKcal(int calories);

  /// No description provided for @monthlyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aylık • {year}-{month}'**
  String monthlyTitle(int year, String month);

  /// No description provided for @monthlyPrevTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Önceki'**
  String get monthlyPrevTooltip;

  /// No description provided for @monthlyNextTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki'**
  String get monthlyNextTooltip;

  /// No description provided for @monthlyBestStreak.
  ///
  /// In tr, this message translates to:
  /// **'En iyi seri: {count}'**
  String monthlyBestStreak(int count);

  /// No description provided for @monthlyWeekdayMon.
  ///
  /// In tr, this message translates to:
  /// **'Pzt'**
  String get monthlyWeekdayMon;

  /// No description provided for @monthlyWeekdayTue.
  ///
  /// In tr, this message translates to:
  /// **'Sal'**
  String get monthlyWeekdayTue;

  /// No description provided for @monthlyWeekdayWed.
  ///
  /// In tr, this message translates to:
  /// **'Çar'**
  String get monthlyWeekdayWed;

  /// No description provided for @monthlyWeekdayThu.
  ///
  /// In tr, this message translates to:
  /// **'Per'**
  String get monthlyWeekdayThu;

  /// No description provided for @monthlyWeekdayFri.
  ///
  /// In tr, this message translates to:
  /// **'Cum'**
  String get monthlyWeekdayFri;

  /// No description provided for @monthlyWeekdaySat.
  ///
  /// In tr, this message translates to:
  /// **'Cmt'**
  String get monthlyWeekdaySat;

  /// No description provided for @monthlyWeekdaySun.
  ///
  /// In tr, this message translates to:
  /// **'Paz'**
  String get monthlyWeekdaySun;

  /// No description provided for @monthlyDayDone.
  ///
  /// In tr, this message translates to:
  /// **'Yapıldı: {done}/{total}'**
  String monthlyDayDone(int done, int total);

  /// No description provided for @templatesMetaMarkerCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} belirteç'**
  String templatesMetaMarkerCount(int count);

  /// No description provided for @templatesMetaMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String templatesMetaMinutes(int minutes);

  /// No description provided for @templatesMetaHours.
  ///
  /// In tr, this message translates to:
  /// **'{hours} saat'**
  String templatesMetaHours(int hours);

  /// No description provided for @templatesMetaWeeks.
  ///
  /// In tr, this message translates to:
  /// **'{weeks} hafta'**
  String templatesMetaWeeks(int weeks);

  /// No description provided for @templatesMetaDaysPerWeek.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün / hafta'**
  String templatesMetaDaysPerWeek(int days);

  /// No description provided for @templatesMetaFastCycle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı döngü'**
  String get templatesMetaFastCycle;

  /// No description provided for @templatesMetaSustainable.
  ///
  /// In tr, this message translates to:
  /// **'Sürdürülebilir'**
  String get templatesMetaSustainable;

  /// No description provided for @templatesMetaLowCarbGrams.
  ///
  /// In tr, this message translates to:
  /// **'< 100 g karb'**
  String get templatesMetaLowCarbGrams;

  /// No description provided for @templatesMetaMinuteRange.
  ///
  /// In tr, this message translates to:
  /// **'45-60 dk'**
  String get templatesMetaMinuteRange;

  /// No description provided for @templatesMetaDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get templatesMetaDaily;

  /// No description provided for @templatesDomainBloodwork.
  ///
  /// In tr, this message translates to:
  /// **'Kan'**
  String get templatesDomainBloodwork;

  /// No description provided for @templatesDomainBreathing.
  ///
  /// In tr, this message translates to:
  /// **'Nefes'**
  String get templatesDomainBreathing;

  /// No description provided for @templatesDomainRoutine.
  ///
  /// In tr, this message translates to:
  /// **'Rutin'**
  String get templatesDomainRoutine;

  /// No description provided for @templatesDomainDiet.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme'**
  String get templatesDomainDiet;

  /// No description provided for @templatesDomainWorkout.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman'**
  String get templatesDomainWorkout;

  /// No description provided for @templatesDomainSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get templatesDomainSleep;

  /// No description provided for @templatesBreathingBoxTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kutu nefes'**
  String get templatesBreathingBoxTitle;

  /// No description provided for @templatesBreathingBoxTagline.
  ///
  /// In tr, this message translates to:
  /// **'Denge ve odaklanma'**
  String get templatesBreathingBoxTagline;

  /// No description provided for @templatesBreathing478Title.
  ///
  /// In tr, this message translates to:
  /// **'4-7-8 tekniği'**
  String get templatesBreathing478Title;

  /// No description provided for @templatesBreathing478Tagline.
  ///
  /// In tr, this message translates to:
  /// **'Uyku öncesi sakinleşme'**
  String get templatesBreathing478Tagline;

  /// No description provided for @templatesBreathingCoherentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlı solunum'**
  String get templatesBreathingCoherentTitle;

  /// No description provided for @templatesBreathingCoherentTagline.
  ///
  /// In tr, this message translates to:
  /// **'Kalp atış hızı değişkenliği'**
  String get templatesBreathingCoherentTagline;

  /// No description provided for @templatesBreathingTriangleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Üçgen nefes'**
  String get templatesBreathingTriangleTitle;

  /// No description provided for @templatesBreathingTriangleTagline.
  ///
  /// In tr, this message translates to:
  /// **'Basit başlangıç'**
  String get templatesBreathingTriangleTagline;

  /// No description provided for @templatesBreathingExtendedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uzatılmış nefes'**
  String get templatesBreathingExtendedTitle;

  /// No description provided for @templatesBreathingExtendedTagline.
  ///
  /// In tr, this message translates to:
  /// **'Parasempatik aktivasyon'**
  String get templatesBreathingExtendedTagline;

  /// No description provided for @templatesBreathingWimHofTitle.
  ///
  /// In tr, this message translates to:
  /// **'Wim Hof'**
  String get templatesBreathingWimHofTitle;

  /// No description provided for @templatesBreathingWimHofTagline.
  ///
  /// In tr, this message translates to:
  /// **'Enerji ve dayanıklılık'**
  String get templatesBreathingWimHofTagline;

  /// No description provided for @templatesRoutineMorningTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sabah rutini'**
  String get templatesRoutineMorningTitle;

  /// No description provided for @templatesRoutineMorningTagline.
  ///
  /// In tr, this message translates to:
  /// **'İdeal bir güne başlangıç'**
  String get templatesRoutineMorningTagline;

  /// No description provided for @templatesRoutineEveningTitle.
  ///
  /// In tr, this message translates to:
  /// **'Akşam rutini'**
  String get templatesRoutineEveningTitle;

  /// No description provided for @templatesRoutineEveningTagline.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme ve hazırlık'**
  String get templatesRoutineEveningTagline;

  /// No description provided for @templatesRoutineDeepWorkTitle.
  ///
  /// In tr, this message translates to:
  /// **'Derin iş bloğu'**
  String get templatesRoutineDeepWorkTitle;

  /// No description provided for @templatesRoutineDeepWorkTagline.
  ///
  /// In tr, this message translates to:
  /// **'90 dk odak seansı'**
  String get templatesRoutineDeepWorkTagline;

  /// No description provided for @templatesDietMediterraneanTitle.
  ///
  /// In tr, this message translates to:
  /// **'Akdeniz diyeti'**
  String get templatesDietMediterraneanTitle;

  /// No description provided for @templatesDietMediterraneanTagline.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli uzun vade'**
  String get templatesDietMediterraneanTagline;

  /// No description provided for @templatesDietLowCarbTitle.
  ///
  /// In tr, this message translates to:
  /// **'Düşük karbonhidrat'**
  String get templatesDietLowCarbTitle;

  /// No description provided for @templatesDietLowCarbTagline.
  ///
  /// In tr, this message translates to:
  /// **'Kan şekeri kontrolü'**
  String get templatesDietLowCarbTagline;

  /// No description provided for @templatesDietFasting168Title.
  ///
  /// In tr, this message translates to:
  /// **'Aralıklı oruç 16/8'**
  String get templatesDietFasting168Title;

  /// No description provided for @templatesDietFasting168Tagline.
  ///
  /// In tr, this message translates to:
  /// **'Metabolik fleksibilite'**
  String get templatesDietFasting168Tagline;

  /// No description provided for @templatesWorkoutPplTitle.
  ///
  /// In tr, this message translates to:
  /// **'Push / Pull / Legs'**
  String get templatesWorkoutPplTitle;

  /// No description provided for @templatesWorkoutPplTagline.
  ///
  /// In tr, this message translates to:
  /// **'Klasik hipertrofi'**
  String get templatesWorkoutPplTagline;

  /// No description provided for @templatesWorkoutFullBodyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm vücut'**
  String get templatesWorkoutFullBodyTitle;

  /// No description provided for @templatesWorkoutFullBodyTagline.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç düzeyi'**
  String get templatesWorkoutFullBodyTagline;

  /// No description provided for @templatesWorkoutZone2Title.
  ///
  /// In tr, this message translates to:
  /// **'Zone 2 kardiyo'**
  String get templatesWorkoutZone2Title;

  /// No description provided for @templatesWorkoutZone2Tagline.
  ///
  /// In tr, this message translates to:
  /// **'Mitokondriyal kapasite'**
  String get templatesWorkoutZone2Tagline;

  /// No description provided for @templatesSleepHygieneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uyku hijyeni protokolü'**
  String get templatesSleepHygieneTitle;

  /// No description provided for @templatesSleepHygieneTagline.
  ///
  /// In tr, this message translates to:
  /// **'Sirkadiyen sıfırlama'**
  String get templatesSleepHygieneTagline;

  /// No description provided for @templatesSleepBlueLightTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mavi ışık diyeti'**
  String get templatesSleepBlueLightTitle;

  /// No description provided for @templatesSleepBlueLightTagline.
  ///
  /// In tr, this message translates to:
  /// **'Melatonin koruması'**
  String get templatesSleepBlueLightTagline;

  /// No description provided for @todayMoodTrendEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ruh hali kaydın yok. Bugünü kaydederek başla.'**
  String get todayMoodTrendEmpty;

  /// No description provided for @todayMoodSaveError.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi. Lütfen tekrar dene.'**
  String get todayMoodSaveError;

  /// No description provided for @todayMoodEmotionHappy.
  ///
  /// In tr, this message translates to:
  /// **'Mutlu'**
  String get todayMoodEmotionHappy;

  /// No description provided for @todayMoodEmotionPeaceful.
  ///
  /// In tr, this message translates to:
  /// **'Huzurlu'**
  String get todayMoodEmotionPeaceful;

  /// No description provided for @todayMoodEmotionMotivated.
  ///
  /// In tr, this message translates to:
  /// **'Motive'**
  String get todayMoodEmotionMotivated;

  /// No description provided for @todayMoodEmotionWorried.
  ///
  /// In tr, this message translates to:
  /// **'Endişeli'**
  String get todayMoodEmotionWorried;

  /// No description provided for @todayMoodEmotionStressed.
  ///
  /// In tr, this message translates to:
  /// **'Stresli'**
  String get todayMoodEmotionStressed;

  /// No description provided for @todayMoodEmotionTired.
  ///
  /// In tr, this message translates to:
  /// **'Yorgun'**
  String get todayMoodEmotionTired;

  /// No description provided for @todayMoodEmotionSad.
  ///
  /// In tr, this message translates to:
  /// **'Üzgün'**
  String get todayMoodEmotionSad;

  /// No description provided for @todayMoodEmotionAngry.
  ///
  /// In tr, this message translates to:
  /// **'Sinirli'**
  String get todayMoodEmotionAngry;

  /// No description provided for @todayMoodEmotionFocused.
  ///
  /// In tr, this message translates to:
  /// **'Odaklı'**
  String get todayMoodEmotionFocused;

  /// No description provided for @todayMoodEmotionJoyful.
  ///
  /// In tr, this message translates to:
  /// **'Neşeli'**
  String get todayMoodEmotionJoyful;

  /// No description provided for @todayMoodEmotionGrateful.
  ///
  /// In tr, this message translates to:
  /// **'Minnettar'**
  String get todayMoodEmotionGrateful;

  /// No description provided for @todayMoodEmotionAnxious.
  ///
  /// In tr, this message translates to:
  /// **'Kaygılı'**
  String get todayMoodEmotionAnxious;

  /// No description provided for @todayMoodTriggerWork.
  ///
  /// In tr, this message translates to:
  /// **'İş'**
  String get todayMoodTriggerWork;

  /// No description provided for @todayMoodTriggerFamily.
  ///
  /// In tr, this message translates to:
  /// **'Aile'**
  String get todayMoodTriggerFamily;

  /// No description provided for @todayMoodTriggerHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get todayMoodTriggerHealth;

  /// No description provided for @todayMoodTriggerMoney.
  ///
  /// In tr, this message translates to:
  /// **'Para'**
  String get todayMoodTriggerMoney;

  /// No description provided for @todayMoodTriggerRelationship.
  ///
  /// In tr, this message translates to:
  /// **'İlişki'**
  String get todayMoodTriggerRelationship;

  /// No description provided for @todayMoodTriggerSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get todayMoodTriggerSleep;

  /// No description provided for @todayMoodTriggerOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get todayMoodTriggerOther;

  /// No description provided for @lifeMeditationOutlineNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir program taslağıdır — seanslar için yukarıdaki adımları kendi temponda uygula.'**
  String get lifeMeditationOutlineNote;

  /// No description provided for @financePortfolioEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz varlık eklemedin.'**
  String get financePortfolioEmptyTitle;

  /// No description provided for @financePortfolioEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Sahip olduğun varlıkların güncel değerini gir; net değerin ve dağılımın burada görünür.'**
  String get financePortfolioEmptyBody;

  /// No description provided for @financePortfolioAddAssetButton.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ekle'**
  String get financePortfolioAddAssetButton;

  /// No description provided for @financePortfolioFormAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ekle'**
  String get financePortfolioFormAddTitle;

  /// No description provided for @financePortfolioFormEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Varlığı düzenle'**
  String get financePortfolioFormEditTitle;

  /// No description provided for @financePortfolioFieldName.
  ///
  /// In tr, this message translates to:
  /// **'Varlık adı'**
  String get financePortfolioFieldName;

  /// No description provided for @financePortfolioFieldType.
  ///
  /// In tr, this message translates to:
  /// **'Tür (örn. nakit, altın, fon)'**
  String get financePortfolioFieldType;

  /// No description provided for @financePortfolioFieldValue.
  ///
  /// In tr, this message translates to:
  /// **'Güncel değer'**
  String get financePortfolioFieldValue;

  /// No description provided for @financeFormSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get financeFormSaveButton;

  /// No description provided for @financeFormDeleteButton.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get financeFormDeleteButton;

  /// No description provided for @financeAssetTypeOther.
  ///
  /// In tr, this message translates to:
  /// **'diğer'**
  String get financeAssetTypeOther;

  /// No description provided for @financeBudgetEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bütçe eklemedin.'**
  String get financeBudgetEmptyTitle;

  /// No description provided for @financeBudgetEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Kategori başına aylık limit belirle; harcaman gerçek işlemlerden otomatik hesaplanır.'**
  String get financeBudgetEmptyBody;

  /// No description provided for @financeBudgetAddButton.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe ekle'**
  String get financeBudgetAddButton;

  /// No description provided for @financeBudgetOfTotal.
  ///
  /// In tr, this message translates to:
  /// **'/ {total} bütçe'**
  String financeBudgetOfTotal(String total);

  /// No description provided for @financeBudgetConsumedPct.
  ///
  /// In tr, this message translates to:
  /// **'%{percent} tüketildi'**
  String financeBudgetConsumedPct(int percent);

  /// No description provided for @financeBudgetFormAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe ekle'**
  String get financeBudgetFormAddTitle;

  /// No description provided for @financeBudgetFormEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bütçeyi düzenle'**
  String get financeBudgetFormEditTitle;

  /// No description provided for @financeBudgetFieldCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get financeBudgetFieldCategory;

  /// No description provided for @financeBudgetFieldLimit.
  ///
  /// In tr, this message translates to:
  /// **'Aylık limit'**
  String get financeBudgetFieldLimit;

  /// No description provided for @financeGoalsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz hedef eklemedin.'**
  String get financeGoalsEmptyTitle;

  /// No description provided for @financeGoalsEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir tasarruf hedefi belirle; ilerlemeni ve tahmini bitişini takip edelim.'**
  String get financeGoalsEmptyBody;

  /// No description provided for @financeGoalsAddButton.
  ///
  /// In tr, this message translates to:
  /// **'Hedef ekle'**
  String get financeGoalsAddButton;

  /// No description provided for @financeGoalsActiveAverage.
  ///
  /// In tr, this message translates to:
  /// **'{count} aktif hedef · ortalama'**
  String financeGoalsActiveAverage(int count);

  /// No description provided for @financeGoalsEtaCompleted.
  ///
  /// In tr, this message translates to:
  /// **'tamamlandı'**
  String get financeGoalsEtaCompleted;

  /// No description provided for @financeGoalsEtaMonths.
  ///
  /// In tr, this message translates to:
  /// **'~{months} ay · ayda {amount}'**
  String financeGoalsEtaMonths(int months, String amount);

  /// No description provided for @financeGoalsEtaNoContribution.
  ///
  /// In tr, this message translates to:
  /// **'aylık katkı belirlenmedi'**
  String get financeGoalsEtaNoContribution;

  /// No description provided for @financeGoalsFormAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hedef ekle'**
  String get financeGoalsFormAddTitle;

  /// No description provided for @financeGoalsFormEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hedefi düzenle'**
  String get financeGoalsFormEditTitle;

  /// No description provided for @financeGoalsFieldName.
  ///
  /// In tr, this message translates to:
  /// **'Hedef adı'**
  String get financeGoalsFieldName;

  /// No description provided for @financeGoalsFieldTarget.
  ///
  /// In tr, this message translates to:
  /// **'Hedef tutar'**
  String get financeGoalsFieldTarget;

  /// No description provided for @financeGoalsFieldCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut tutar'**
  String get financeGoalsFieldCurrent;

  /// No description provided for @financeGoalsFieldMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık katkı'**
  String get financeGoalsFieldMonthly;

  /// No description provided for @financeSubsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz abonelik eklemedin.'**
  String get financeSubsEmptyTitle;

  /// No description provided for @financeSubsEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Aktif aboneliklerini ekle; aylık toplam maliyetini tek yerde gör.'**
  String get financeSubsEmptyBody;

  /// No description provided for @financeSubsAddSubscriptionButton.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik ekle'**
  String get financeSubsAddSubscriptionButton;

  /// No description provided for @financeSubsActiveCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} aktif abonelik'**
  String financeSubsActiveCount(int count);

  /// No description provided for @financeSubsPerMonth.
  ///
  /// In tr, this message translates to:
  /// **'/ ay'**
  String get financeSubsPerMonth;

  /// No description provided for @financeSubsPerYear.
  ///
  /// In tr, this message translates to:
  /// **'/ yıl'**
  String get financeSubsPerYear;

  /// No description provided for @financeSubsFormAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik ekle'**
  String get financeSubsFormAddTitle;

  /// No description provided for @financeSubsFormEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliği düzenle'**
  String get financeSubsFormEditTitle;

  /// No description provided for @financeSubsFieldName.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get financeSubsFieldName;

  /// No description provided for @financeSubsFieldAmount.
  ///
  /// In tr, this message translates to:
  /// **'Tutar'**
  String get financeSubsFieldAmount;

  /// No description provided for @financeSubsFieldCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori (örn. eğlence)'**
  String get financeSubsFieldCategory;

  /// No description provided for @financeSubsPeriodMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get financeSubsPeriodMonthly;

  /// No description provided for @financeSubsPeriodYearly.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık'**
  String get financeSubsPeriodYearly;

  /// No description provided for @diagnosticsTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ayar · Tanılama'**
  String get diagnosticsTopBarLabel;

  /// No description provided for @diagnosticsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tanılama'**
  String get diagnosticsTitle;

  /// No description provided for @diagnosticsIntro.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosya teknik bilgiyi ve son log\'ları içerir; sorun giderme için kullanılır.'**
  String get diagnosticsIntro;

  /// No description provided for @diagnosticsGenerating.
  ///
  /// In tr, this message translates to:
  /// **'Üretiliyor...'**
  String get diagnosticsGenerating;

  /// No description provided for @diagnosticsGenerateExport.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur ve Dışa Aktar'**
  String get diagnosticsGenerateExport;

  /// No description provided for @diagnosticsExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarma başarısız'**
  String get diagnosticsExportFailed;

  /// No description provided for @diagnosticsExportSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Tanılama dışa aktarıldı'**
  String get diagnosticsExportSuccess;

  /// No description provided for @diagnosticsLastGenerated.
  ///
  /// In tr, this message translates to:
  /// **'Son üretilen'**
  String get diagnosticsLastGenerated;

  /// No description provided for @diagnosticsCopyPath.
  ///
  /// In tr, this message translates to:
  /// **'Yolu kopyala'**
  String get diagnosticsCopyPath;

  /// No description provided for @diagnosticsPathCopied.
  ///
  /// In tr, this message translates to:
  /// **'Yol kopyalandı'**
  String get diagnosticsPathCopied;

  /// No description provided for @settingsHouseholdBackToSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsHouseholdBackToSettings;

  /// No description provided for @settingsHouseholdCodeCopiedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Kod panoya kopyalandı'**
  String get settingsHouseholdCodeCopiedSnack;

  /// No description provided for @aiJournalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı Giriş'**
  String get aiJournalTitle;

  /// No description provided for @aiJournalInstruction.
  ///
  /// In tr, this message translates to:
  /// **'Bugün ne yaptığını anlat, senin için kaydedeyim.'**
  String get aiJournalInstruction;

  /// No description provided for @aiJournalHint.
  ///
  /// In tr, this message translates to:
  /// **'örn. \"45 dk antrenman yaptım, ~500 kalori tavuklu salata yedim, 2 L su içtim, 30 dk matematik çalıştım\"'**
  String get aiJournalHint;

  /// No description provided for @aiJournalSubmitButton.
  ///
  /// In tr, this message translates to:
  /// **'Analiz Et ve Kaydet'**
  String get aiJournalSubmitButton;

  /// No description provided for @aiJournalStatusAnalyzing.
  ///
  /// In tr, this message translates to:
  /// **'Analiz ediliyor…'**
  String get aiJournalStatusAnalyzing;

  /// No description provided for @aiJournalStatusApplying.
  ///
  /// In tr, this message translates to:
  /// **'Uygulanıyor…'**
  String get aiJournalStatusApplying;

  /// No description provided for @aiJournalStatusCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal edildi.'**
  String get aiJournalStatusCancelled;

  /// No description provided for @aiJournalStatusApplied.
  ///
  /// In tr, this message translates to:
  /// **'{count} işlem uygulandı'**
  String aiJournalStatusApplied(int count);

  /// No description provided for @aiJournalStatusError.
  ///
  /// In tr, this message translates to:
  /// **'Hata: {error}'**
  String aiJournalStatusError(String error);

  /// No description provided for @routinesBuilderSaveFailedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi: {error}'**
  String routinesBuilderSaveFailedSnack(String error);

  /// No description provided for @healthNoTrainingYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz antrenman kaydı yok. Egzersizini ekleyince burada görünecek.'**
  String get healthNoTrainingYet;

  /// No description provided for @healthNoBodyDataYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz vücut kompozisyonu verisi yok.'**
  String get healthNoBodyDataYet;

  /// No description provided for @healthNoNutritionYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz beslenme kaydı yok. Öğünlerini ekleyince burada görünecek.'**
  String get healthNoNutritionYet;

  /// No description provided for @healthNoMealsLogged.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için kayıtlı öğün yok.'**
  String get healthNoMealsLogged;

  /// No description provided for @healthBiologyTopBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık · Biyoloji'**
  String get healthBiologyTopBarLabel;

  /// No description provided for @healthNoVitalsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz vital ölçümü yok.'**
  String get healthNoVitalsYet;

  /// No description provided for @healthNoBloodPanelYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kan paneli kaydı yok.'**
  String get healthNoBloodPanelYet;

  /// No description provided for @healthNoNutrientPanelYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz besin paneli kaydı yok.'**
  String get healthNoNutrientPanelYet;

  /// No description provided for @healthSupplementStackTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün takviyeleri'**
  String get healthSupplementStackTitle;

  /// No description provided for @archivedCatsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş Kategoriler'**
  String get archivedCatsTitle;

  /// No description provided for @archivedCatsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş başlık yok'**
  String get archivedCatsEmptyTitle;

  /// No description provided for @archivedCatsEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Burada görmek için bir kategoriyi arşivle.'**
  String get archivedCatsEmptyMessage;

  /// No description provided for @archivedCatsErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arşivlenmiş kategoriler yüklenemedi'**
  String get archivedCatsErrorTitle;

  /// No description provided for @archivedCatsErrorMessage.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen tekrar dene.'**
  String get archivedCatsErrorMessage;

  /// No description provided for @archivedCatsUnitLabel.
  ///
  /// In tr, this message translates to:
  /// **'Birim: {unit}'**
  String archivedCatsUnitLabel(String unit);

  /// No description provided for @archivedCatsUnarchiveTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Arşivden çıkar'**
  String get archivedCatsUnarchiveTooltip;

  /// No description provided for @archivedCatsUnarchivedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Kategori arşivden çıkarıldı'**
  String get archivedCatsUnarchivedSnack;

  /// No description provided for @archivedCatsActionFailedSnack.
  ///
  /// In tr, this message translates to:
  /// **'İşlem başarısız'**
  String get archivedCatsActionFailedSnack;

  /// No description provided for @archivedCatsTypeBoolean.
  ///
  /// In tr, this message translates to:
  /// **'Evet/Hayır'**
  String get archivedCatsTypeBoolean;

  /// No description provided for @archivedCatsTypeText.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get archivedCatsTypeText;

  /// No description provided for @archivedCatsTypeScale.
  ///
  /// In tr, this message translates to:
  /// **'Ölçek'**
  String get archivedCatsTypeScale;

  /// No description provided for @archivedCatsTypeNumeric.
  ///
  /// In tr, this message translates to:
  /// **'Sayısal'**
  String get archivedCatsTypeNumeric;

  /// No description provided for @sysRecoverySecurityWarning.
  ///
  /// In tr, this message translates to:
  /// **'GÜVENLİK UYARISI'**
  String get sysRecoverySecurityWarning;

  /// No description provided for @sysRecoveryDbFailed.
  ///
  /// In tr, this message translates to:
  /// **'Veritabanı açılamadı.'**
  String get sysRecoveryDbFailed;

  /// No description provided for @sysRecoveryRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get sysRecoveryRetry;

  /// No description provided for @sysRecoveryResetLocalDestructive.
  ///
  /// In tr, this message translates to:
  /// **'Yerel veriyi sıfırla (yıkıcı)'**
  String get sysRecoveryResetLocalDestructive;

  /// No description provided for @sysRecoveryResetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Yerel Veriler Sıfırlansın mı?'**
  String get sysRecoveryResetTitle;

  /// No description provided for @sysRecoveryResetWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem tüm yerel sağlık, finans ve kişisel verilerini KALICI olarak silecek.'**
  String get sysRecoveryResetWarning;

  /// No description provided for @sysRecoveryResetIrreversible.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz.'**
  String get sysRecoveryResetIrreversible;

  /// No description provided for @sysRecoveryCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get sysRecoveryCancel;

  /// No description provided for @sysRecoveryResetEverything.
  ///
  /// In tr, this message translates to:
  /// **'HER ŞEYİ SIFIRLA'**
  String get sysRecoveryResetEverything;

  /// No description provided for @sysRecoveryConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlamayı Onayla'**
  String get sysRecoveryConfirmTitle;

  /// No description provided for @sysRecoveryTypeToConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onaylamak için \"{token}\" yaz:'**
  String sysRecoveryTypeToConfirm(String token);

  /// No description provided for @sysRecoveryConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get sysRecoveryConfirm;

  /// No description provided for @sysRecoveryResetFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlama başarısız: {error}'**
  String sysRecoveryResetFailed(String error);

  /// No description provided for @safeRecoveryCriticalError.
  ///
  /// In tr, this message translates to:
  /// **'KRİTİK HATA'**
  String get safeRecoveryCriticalError;

  /// No description provided for @safeRecoveryHeadline.
  ///
  /// In tr, this message translates to:
  /// **'Bir şey ters gitti.'**
  String get safeRecoveryHeadline;

  /// No description provided for @safeRecoveryQuote.
  ///
  /// In tr, this message translates to:
  /// **'\"LifeOS güvenle devam edemiyor. Uygulamayı yeniden başlatmayı dene.\"'**
  String get safeRecoveryQuote;

  /// No description provided for @safeRecoveryRestart.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı yeniden başlat'**
  String get safeRecoveryRestart;

  /// No description provided for @safeRecoveryResetLocal.
  ///
  /// In tr, this message translates to:
  /// **'Yerel veriyi sıfırla'**
  String get safeRecoveryResetLocal;

  /// No description provided for @safeRecoveryResetDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Veriyi sıfırla?'**
  String get safeRecoveryResetDialogTitle;

  /// No description provided for @safeRecoveryResetDialogBody.
  ///
  /// In tr, this message translates to:
  /// **'Tüm yerel veriler silinecek. Bu işlem geri alınamaz.'**
  String get safeRecoveryResetDialogBody;

  /// No description provided for @safeRecoveryResetDialogCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get safeRecoveryResetDialogCancel;

  /// No description provided for @safeRecoveryResetDialogConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get safeRecoveryResetDialogConfirm;

  /// No description provided for @backFabLabel.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get backFabLabel;

  /// No description provided for @dosedTagAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get dosedTagAdd;

  /// No description provided for @aiConfirmReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yapay Zeka Sonuçlarını İncele'**
  String get aiConfirmReviewTitle;

  /// No description provided for @aiConfirmActionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eylemleri Onayla'**
  String get aiConfirmActionsTitle;

  /// No description provided for @aiConfirmConfidence.
  ///
  /// In tr, this message translates to:
  /// **'Güven: %{percent}'**
  String aiConfirmConfidence(int percent);

  /// No description provided for @aiConfirmCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get aiConfirmCancel;

  /// No description provided for @aiConfirmApplyActions.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Eylemi uygula} other{{count} eylemi uygula}}'**
  String aiConfirmApplyActions(int count);

  /// No description provided for @lifeGoalActiveGoalsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz aktif hedef yok. Yukarıdan ilk hedefini oluştur.'**
  String get lifeGoalActiveGoalsEmpty;

  /// No description provided for @educationPomodoroFocusTip.
  ///
  /// In tr, this message translates to:
  /// **'Odak penceresini koru — en zorlu işi bu seansa al, dikkat dağıtanları sonraya bırak.'**
  String get educationPomodoroFocusTip;

  /// No description provided for @educationPomodoroFocusLabel.
  ///
  /// In tr, this message translates to:
  /// **'Odak seansı'**
  String get educationPomodoroFocusLabel;

  /// No description provided for @educationPomodoroBreakLabel.
  ///
  /// In tr, this message translates to:
  /// **'Mola'**
  String get educationPomodoroBreakLabel;

  /// No description provided for @educationPomodoroSessionsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bugün henüz tamamlanan seans yok. İlk odak seansını bitirince burada görünecek.'**
  String get educationPomodoroSessionsEmpty;

  /// No description provided for @educationPomodoroStatusDone.
  ///
  /// In tr, this message translates to:
  /// **'tamam'**
  String get educationPomodoroStatusDone;

  /// No description provided for @educationPomodoroDurationMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String educationPomodoroDurationMinutes(int minutes);

  /// No description provided for @educationPomodoroDurationHoursMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{hours}sa {minutes}dk'**
  String educationPomodoroDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @stressLevelOptimal.
  ///
  /// In tr, this message translates to:
  /// **'İyi durumda – Hazır'**
  String get stressLevelOptimal;

  /// No description provided for @stressLevelLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük Stres'**
  String get stressLevelLow;

  /// No description provided for @stressLevelModerate.
  ///
  /// In tr, this message translates to:
  /// **'Orta Düzey Yük'**
  String get stressLevelModerate;

  /// No description provided for @stressLevelHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek Zorlanma'**
  String get stressLevelHigh;

  /// No description provided for @stressLevelOverreached.
  ///
  /// In tr, this message translates to:
  /// **'Aşırı Yüklenme'**
  String get stressLevelOverreached;

  /// No description provided for @stressFactorHrv.
  ///
  /// In tr, this message translates to:
  /// **'HRV (RMSSD)'**
  String get stressFactorHrv;

  /// No description provided for @stressFactorRestingHr.
  ///
  /// In tr, this message translates to:
  /// **'İstirahat Nabzı'**
  String get stressFactorRestingHr;

  /// No description provided for @stressFactorSleepDebt.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Borcu'**
  String get stressFactorSleepDebt;

  /// No description provided for @stressFactorTrainingLoad.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman Yükü'**
  String get stressFactorTrainingLoad;

  /// No description provided for @stressFactorNasaTlx.
  ///
  /// In tr, this message translates to:
  /// **'Öznel (NASA-TLX)'**
  String get stressFactorNasaTlx;

  /// No description provided for @recoveryLevelReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazır'**
  String get recoveryLevelReady;

  /// No description provided for @recoveryLevelModerate.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get recoveryLevelModerate;

  /// No description provided for @recoveryLevelFatigued.
  ///
  /// In tr, this message translates to:
  /// **'Yorgun'**
  String get recoveryLevelFatigued;

  /// No description provided for @recoveryLevelRest.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme'**
  String get recoveryLevelRest;

  /// No description provided for @recoveryRecHrvBelowBaseline.
  ///
  /// In tr, this message translates to:
  /// **'HRV temel seviyenin altında, hafif bir gün düşünün'**
  String get recoveryRecHrvBelowBaseline;

  /// No description provided for @recoveryRecHrvSuppressed.
  ///
  /// In tr, this message translates to:
  /// **'HRV belirgin şekilde baskılanmış, dinlenmeye öncelik verin'**
  String get recoveryRecHrvSuppressed;

  /// No description provided for @recoveryRecRestingHrElevated.
  ///
  /// In tr, this message translates to:
  /// **'İstirahat nabzı {bpm} bpm yükselmiş'**
  String recoveryRecRestingHrElevated(int bpm);

  /// No description provided for @recoveryRecLowSleep.
  ///
  /// In tr, this message translates to:
  /// **'Dün gece yalnızca {hours} saat uyku'**
  String recoveryRecLowSleep(String hours);

  /// No description provided for @recoveryRecSleepDebt.
  ///
  /// In tr, this message translates to:
  /// **'{hours} saatlik birikmiş uyku borcu'**
  String recoveryRecSleepDebt(String hours);

  /// No description provided for @recoveryRecHighTrainingLoad.
  ///
  /// In tr, this message translates to:
  /// **'Son zamanlarda yüksek antrenman yükü, toparlanmayı izleyin'**
  String get recoveryRecHighTrainingLoad;

  /// No description provided for @recoveryRecGood.
  ///
  /// In tr, this message translates to:
  /// **'Toparlanma iyi görünüyor, antrenmana hazırsınız'**
  String get recoveryRecGood;

  /// No description provided for @financeTodayNoTransactions.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için işlem yok.'**
  String get financeTodayNoTransactions;

  /// No description provided for @categoriesHeading.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler'**
  String get categoriesHeading;

  /// No description provided for @brainMoodSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi. Lütfen tekrar dene.'**
  String get brainMoodSaveFailed;

  /// No description provided for @brainMoodScaleVeryBad.
  ///
  /// In tr, this message translates to:
  /// **'çok kötü'**
  String get brainMoodScaleVeryBad;

  /// No description provided for @brainMoodScaleBad.
  ///
  /// In tr, this message translates to:
  /// **'kötü'**
  String get brainMoodScaleBad;

  /// No description provided for @brainMoodScaleOkay.
  ///
  /// In tr, this message translates to:
  /// **'orta'**
  String get brainMoodScaleOkay;

  /// No description provided for @brainMoodScaleGood.
  ///
  /// In tr, this message translates to:
  /// **'iyi'**
  String get brainMoodScaleGood;

  /// No description provided for @brainMoodScaleVeryGood.
  ///
  /// In tr, this message translates to:
  /// **'çok iyi'**
  String get brainMoodScaleVeryGood;

  /// No description provided for @brainEnergyScaleVeryLow.
  ///
  /// In tr, this message translates to:
  /// **'çok düşük'**
  String get brainEnergyScaleVeryLow;

  /// No description provided for @brainEnergyScaleLow.
  ///
  /// In tr, this message translates to:
  /// **'düşük'**
  String get brainEnergyScaleLow;

  /// No description provided for @brainEnergyScaleMedium.
  ///
  /// In tr, this message translates to:
  /// **'orta'**
  String get brainEnergyScaleMedium;

  /// No description provided for @brainEnergyScaleHigh.
  ///
  /// In tr, this message translates to:
  /// **'yüksek'**
  String get brainEnergyScaleHigh;

  /// No description provided for @brainEnergyScaleVeryHigh.
  ///
  /// In tr, this message translates to:
  /// **'çok yüksek'**
  String get brainEnergyScaleVeryHigh;

  /// No description provided for @brainCycleSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi. Lütfen tekrar dene.'**
  String get brainCycleSaveFailed;

  /// No description provided for @brainCyclePhaseBlurbMenstrual.
  ///
  /// In tr, this message translates to:
  /// **'Döngünün başı. Kendine alan tanı.'**
  String get brainCyclePhaseBlurbMenstrual;

  /// No description provided for @brainCyclePhaseBlurbFollicular.
  ///
  /// In tr, this message translates to:
  /// **'Enerji yükselir. Yeni şeylere iyi zaman.'**
  String get brainCyclePhaseBlurbFollicular;

  /// No description provided for @brainCyclePhaseBlurbOvulation.
  ///
  /// In tr, this message translates to:
  /// **'Tepe enerji penceresi.'**
  String get brainCyclePhaseBlurbOvulation;

  /// No description provided for @brainCyclePhaseBlurbLuteal.
  ///
  /// In tr, this message translates to:
  /// **'Yavaşlama dönemi. Dinlenmeye öncelik.'**
  String get brainCyclePhaseBlurbLuteal;

  /// No description provided for @onboardingRecoAddFailed.
  ///
  /// In tr, this message translates to:
  /// **'Eklenemedi. Lütfen tekrar dene.'**
  String get onboardingRecoAddFailed;

  /// No description provided for @onboardingRecoAddedWithProgram.
  ///
  /// In tr, this message translates to:
  /// **'✓ {count} rutin + 1 program eklendi'**
  String onboardingRecoAddedWithProgram(int count);

  /// No description provided for @onboardingRecoAddedRoutinesOnly.
  ///
  /// In tr, this message translates to:
  /// **'✓ {count} rutin eklendi'**
  String onboardingRecoAddedRoutinesOnly(int count);

  /// No description provided for @onboardingRecoProgramSleepReset7.
  ///
  /// In tr, this message translates to:
  /// **'7 Günlük Uyku Reset'**
  String get onboardingRecoProgramSleepReset7;

  /// No description provided for @onboardingRecoProgramMorningReset21.
  ///
  /// In tr, this message translates to:
  /// **'21 Günlük Sabah Reset'**
  String get onboardingRecoProgramMorningReset21;

  /// No description provided for @onboardingRecoProgramHabit66.
  ///
  /// In tr, this message translates to:
  /// **'66 Günlük Yeni Habit'**
  String get onboardingRecoProgramHabit66;

  /// No description provided for @todayHydrationAddButton.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get todayHydrationAddButton;

  /// No description provided for @healthInsightSleepDebtTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birikmiş Uyku Borcu'**
  String get healthInsightSleepDebtTitle;

  /// No description provided for @healthInsightSleepDebtReason.
  ///
  /// In tr, this message translates to:
  /// **'Geçtiğimiz haftada {hours} saatlik uyku borcu tespit edildi. AASM gecede 7+ saat önerir.'**
  String healthInsightSleepDebtReason(String hours);

  /// No description provided for @healthInsightSleepDebtStep1.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki birkaç gece 30-60 dakika ekstra uyumayı hedefleyin'**
  String get healthInsightSleepDebtStep1;

  /// No description provided for @healthInsightSleepDebtStep2.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlı bir uyku programı sürdürün'**
  String get healthInsightSleepDebtStep2;

  /// No description provided for @healthInsightSleepDebtStep3.
  ///
  /// In tr, this message translates to:
  /// **'Yatmadan 1 saat önce ekran süresini sınırlayın'**
  String get healthInsightSleepDebtStep3;

  /// No description provided for @healthInsightLoadSpikeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman Yükü Sıçraması'**
  String get healthInsightLoadSpikeTitle;

  /// No description provided for @healthInsightLoadSpikeReason.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık antrenman yükü geçen haftaya göre %{percent} arttı. Hızlı yük artışları yaralanma riskini yükseltebilir.'**
  String healthInsightLoadSpikeReason(int percent);

  /// No description provided for @healthInsightLoadSpikeStep1.
  ///
  /// In tr, this message translates to:
  /// **'Daha hafif bir seans veya aktif toparlanma günü düşünün'**
  String get healthInsightLoadSpikeStep1;

  /// No description provided for @healthInsightLoadSpikeStep2.
  ///
  /// In tr, this message translates to:
  /// **'Olağandışı yorgunluk veya eklem rahatsızlığı için kendinizi izleyin'**
  String get healthInsightLoadSpikeStep2;

  /// No description provided for @healthInsightLoadSpikeStep3.
  ///
  /// In tr, this message translates to:
  /// **'Antrenman yükünü haftada %10-15 oranında kademeli artırın'**
  String get healthInsightLoadSpikeStep3;

  /// No description provided for @healthInsightStressHighTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek Stres Tespit Edildi'**
  String get healthInsightStressHighTitle;

  /// No description provided for @healthInsightStressHighReason.
  ///
  /// In tr, this message translates to:
  /// **'Stres puanınız {score}/100. {detail}'**
  String healthInsightStressHighReason(int score, String detail);

  /// No description provided for @healthInsightStressHighStep1.
  ///
  /// In tr, this message translates to:
  /// **'5 dakikalık bir nefes egzersizi deneyin'**
  String get healthInsightStressHighStep1;

  /// No description provided for @healthInsightStressHighStep2.
  ///
  /// In tr, this message translates to:
  /// **'Mümkünse dışarıda kısa bir yürüyüş yapın'**
  String get healthInsightStressHighStep2;

  /// No description provided for @healthInsightStressHighStep3.
  ///
  /// In tr, this message translates to:
  /// **'Farkındalık için stresinize neyin yol açtığını not etmeyi düşünün'**
  String get healthInsightStressHighStep3;

  /// No description provided for @healthInsightNutritionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme Hedef Dışı'**
  String get healthInsightNutritionTitle;

  /// No description provided for @healthInsightNutritionReason.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme uyum puanınız {score}/100.'**
  String healthInsightNutritionReason(int score);

  /// No description provided for @healthInsightNutritionStep1.
  ///
  /// In tr, this message translates to:
  /// **'Kalori ve makro hedeflerinizi gözden geçirin'**
  String get healthInsightNutritionStep1;

  /// No description provided for @healthInsightNutritionStep2.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki 2-3 gün için öğünlerinizi önceden planlayın'**
  String get healthInsightNutritionStep2;

  /// No description provided for @healthInsightNutritionStep3.
  ///
  /// In tr, this message translates to:
  /// **'Takip zorsa önce protein alımına odaklanın'**
  String get healthInsightNutritionStep3;

  /// No description provided for @healthInsightCardioTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kardiyometabolik Metrikler'**
  String get healthInsightCardioTitle;

  /// No description provided for @healthInsightCardioReason.
  ///
  /// In tr, this message translates to:
  /// **'Bazı kardiyometabolik göstergeler normal aralığın dışında. {detail}'**
  String healthInsightCardioReason(String detail);

  /// No description provided for @healthInsightCardioStep1.
  ///
  /// In tr, this message translates to:
  /// **'Bu eğilimleri sağlık uzmanınızla görüşün'**
  String get healthInsightCardioStep1;

  /// No description provided for @healthInsightCardioStep2.
  ///
  /// In tr, this message translates to:
  /// **'Düzenli takibi sürdürün'**
  String get healthInsightCardioStep2;

  /// No description provided for @healthInsightCardioDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir tıbbi teşhis değildir. Klinik yorum için lütfen bir sağlık uzmanına danışın.'**
  String get healthInsightCardioDisclaimer;

  /// No description provided for @healthInsightSystemStrainTitleHigh.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Yükü Yüksek'**
  String get healthInsightSystemStrainTitleHigh;

  /// No description provided for @healthInsightSystemStrainTitleElevated.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Yükü Artmış'**
  String get healthInsightSystemStrainTitleElevated;

  /// No description provided for @healthInsightSystemStrainReason.
  ///
  /// In tr, this message translates to:
  /// **'Bileşik yük puanı: {score}/100. {factor}'**
  String healthInsightSystemStrainReason(int score, String factor);

  /// No description provided for @healthInsightSystemStrainFallbackFactor.
  ///
  /// In tr, this message translates to:
  /// **'Birden fazla stres sinyali tespit edildi.'**
  String get healthInsightSystemStrainFallbackFactor;

  /// No description provided for @healthInsightSystemStrainStep1.
  ///
  /// In tr, this message translates to:
  /// **'Bu gece 8+ saat uykuya öncelik verin'**
  String get healthInsightSystemStrainStep1;

  /// No description provided for @healthInsightSystemStrainStep2.
  ///
  /// In tr, this message translates to:
  /// **'Bir dinlenme veya aktif toparlanma günü düşünün'**
  String get healthInsightSystemStrainStep2;

  /// No description provided for @healthInsightSystemStrainStep3.
  ///
  /// In tr, this message translates to:
  /// **'Kafein ve uyarıcı alımını azaltın'**
  String get healthInsightSystemStrainStep3;

  /// No description provided for @healthInsightAutonomicTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sempatik Aktivite Artmış'**
  String get healthInsightAutonomicTitle;

  /// No description provided for @healthInsightAutonomicStep1.
  ///
  /// In tr, this message translates to:
  /// **'Derin nefes veya kutu nefesi (4-7-8 düzeni) uygulayın'**
  String get healthInsightAutonomicStep1;

  /// No description provided for @healthInsightAutonomicStep2.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek yoğunluklu antrenmanı geçici olarak sınırlayın'**
  String get healthInsightAutonomicStep2;

  /// No description provided for @healthInsightAutonomicStep3.
  ///
  /// In tr, this message translates to:
  /// **'Parasempatik aktivasyona odaklanın: doğa yürüyüşleri, meditasyon'**
  String get healthInsightAutonomicStep3;

  /// No description provided for @healthInsightCardioRiskTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kardiyometabolik Risk Artmış'**
  String get healthInsightCardioRiskTitle;

  /// No description provided for @healthInsightCardioRiskReason.
  ///
  /// In tr, this message translates to:
  /// **'Risk puanı: {score}/100. {factor}'**
  String healthInsightCardioRiskReason(int score, String factor);

  /// No description provided for @healthInsightCardioRiskFallbackFactor.
  ///
  /// In tr, this message translates to:
  /// **'Birden fazla risk faktörü belirlendi.'**
  String get healthInsightCardioRiskFallbackFactor;

  /// No description provided for @healthInsightCardioRiskStep1.
  ///
  /// In tr, this message translates to:
  /// **'Risk profilinizi sağlık uzmanınızla görüşün'**
  String get healthInsightCardioRiskStep1;

  /// No description provided for @healthInsightCardioRiskStep2.
  ///
  /// In tr, this message translates to:
  /// **'Değiştirilebilir faktörlere odaklanın: egzersiz, beslenme, stres yönetimi'**
  String get healthInsightCardioRiskStep2;

  /// No description provided for @healthInsightCrpSpikeTitle.
  ///
  /// In tr, this message translates to:
  /// **'İltihaplanma Sıçraması Tespit Edildi'**
  String get healthInsightCrpSpikeTitle;

  /// No description provided for @healthInsightCrpSpikeStep1.
  ///
  /// In tr, this message translates to:
  /// **'Belirtileri izleyin ve herhangi bir hastalığı kaydedin'**
  String get healthInsightCrpSpikeStep1;

  /// No description provided for @healthInsightCrpSpikeStep2.
  ///
  /// In tr, this message translates to:
  /// **'Yeterli dinlenme ve toparlanma sağlayın'**
  String get healthInsightCrpSpikeStep2;

  /// No description provided for @healthInsightCrpSpikeStep3.
  ///
  /// In tr, this message translates to:
  /// **'2-4 hafta içinde takip CRP testi düşünün'**
  String get healthInsightCrpSpikeStep3;

  /// No description provided for @healthInsightScreeningOverdueTitle.
  ///
  /// In tr, this message translates to:
  /// **'{count} Tarama Zamanı Geldi'**
  String healthInsightScreeningOverdueTitle(int count);

  /// No description provided for @healthInsightScreeningOverdueReason.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Planlanması gerekebilecek {count} koruyucu taramanız var.}}'**
  String healthInsightScreeningOverdueReason(int count);

  /// No description provided for @healthInsightScreeningOverdueStep1.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık Zaman Tüneli\'nde tarama programınızı gözden geçirin'**
  String get healthInsightScreeningOverdueStep1;

  /// No description provided for @healthInsightScreeningOverdueStep2.
  ///
  /// In tr, this message translates to:
  /// **'Zamanı geçmiş kontrolleri sağlık uzmanınızla planlayın'**
  String get healthInsightScreeningOverdueStep2;

  /// No description provided for @healthInsightScreeningOverdueDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Genel farkındalık hatırlatıcıları. Gerçek tarama programınızı sağlık uzmanınız belirler.'**
  String get healthInsightScreeningOverdueDisclaimer;

  /// No description provided for @healthInsightDimensionScoreReason.
  ///
  /// In tr, this message translates to:
  /// **'Puan: {score}/100. {detail}'**
  String healthInsightDimensionScoreReason(int score, String detail);

  /// No description provided for @healthInsightFitnessLowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fitness Dikkat Gerektiriyor'**
  String get healthInsightFitnessLowTitle;

  /// No description provided for @healthInsightFitnessModerateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fitness Geliştirilebilir'**
  String get healthInsightFitnessModerateTitle;

  /// No description provided for @healthInsightStrengthLowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kuvvet Dikkat Gerektiriyor'**
  String get healthInsightStrengthLowTitle;

  /// No description provided for @healthInsightStrengthModerateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kuvvet Geliştirilebilir'**
  String get healthInsightStrengthModerateTitle;

  /// No description provided for @healthInsightSleepLowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Dikkat Gerektiriyor'**
  String get healthInsightSleepLowTitle;

  /// No description provided for @healthInsightSleepModerateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uyku Geliştirilebilir'**
  String get healthInsightSleepModerateTitle;

  /// No description provided for @healthInsightNutritionLowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme Dikkat Gerektiriyor'**
  String get healthInsightNutritionLowTitle;

  /// No description provided for @healthInsightNutritionModerateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Beslenme Geliştirilebilir'**
  String get healthInsightNutritionModerateTitle;

  /// No description provided for @healthInsightStressLowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Stres Dikkat Gerektiriyor'**
  String get healthInsightStressLowTitle;

  /// No description provided for @healthInsightStressModerateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Stres Geliştirilebilir'**
  String get healthInsightStressModerateTitle;

  /// No description provided for @healthInsightCardiometabolicLowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kardiyometabolik Dikkat Gerektiriyor'**
  String get healthInsightCardiometabolicLowTitle;

  /// No description provided for @healthInsightCardiometabolicModerateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kardiyometabolik Geliştirilebilir'**
  String get healthInsightCardiometabolicModerateTitle;

  /// No description provided for @healthInsightFitnessActionStep1.
  ///
  /// In tr, this message translates to:
  /// **'Haftada 150+ dakika orta yoğunlukta aktivite hedefleyin (WHO)'**
  String get healthInsightFitnessActionStep1;

  /// No description provided for @healthInsightFitnessActionStep2.
  ///
  /// In tr, this message translates to:
  /// **'10 dakikalık yürüyüş seanslarıyla başlayıp kademeli artırın'**
  String get healthInsightFitnessActionStep2;

  /// No description provided for @healthInsightStrengthActionStep1.
  ///
  /// In tr, this message translates to:
  /// **'Haftada 2+ kuvvet antrenmanı gününü hedefleyin (WHO)'**
  String get healthInsightStrengthActionStep1;

  /// No description provided for @healthInsightStrengthActionStep2.
  ///
  /// In tr, this message translates to:
  /// **'Büyük kas grupları için bileşik hareketlere odaklanın'**
  String get healthInsightStrengthActionStep2;

  /// No description provided for @healthInsightSleepActionStep1.
  ///
  /// In tr, this message translates to:
  /// **'Gecede 7+ saat uykuyu hedefleyin (AASM)'**
  String get healthInsightSleepActionStep1;

  /// No description provided for @healthInsightSleepActionStep2.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlı bir uyku programı tutun'**
  String get healthInsightSleepActionStep2;

  /// No description provided for @healthInsightNutritionActionStep1.
  ///
  /// In tr, this message translates to:
  /// **'Daha iyi takip için öğünleri tutarlı şekilde kaydedin'**
  String get healthInsightNutritionActionStep1;

  /// No description provided for @healthInsightNutritionActionStep2.
  ///
  /// In tr, this message translates to:
  /// **'Önce protein hedeflerine ulaşmaya odaklanın'**
  String get healthInsightNutritionActionStep2;

  /// No description provided for @healthInsightStressActionStep1.
  ///
  /// In tr, this message translates to:
  /// **'Doğru değerlendirme için PSS-10\'u tamamlamayı düşünün'**
  String get healthInsightStressActionStep1;

  /// No description provided for @healthInsightStressActionStep2.
  ///
  /// In tr, this message translates to:
  /// **'Her gün 5 dakika nefes çalışması veya meditasyon deneyin'**
  String get healthInsightStressActionStep2;

  /// No description provided for @healthInsightCardiometabolicActionStep1.
  ///
  /// In tr, this message translates to:
  /// **'Düzenli takibi sürdürün'**
  String get healthInsightCardiometabolicActionStep1;

  /// No description provided for @healthInsightCardiometabolicActionStep2.
  ///
  /// In tr, this message translates to:
  /// **'Yorum için sağlık uzmanınıza danışın'**
  String get healthInsightCardiometabolicActionStep2;

  /// No description provided for @screeningAnnualCheckupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık Sağlık Kontrolü'**
  String get screeningAnnualCheckupTitle;

  /// No description provided for @screeningAnnualCheckupRationale.
  ///
  /// In tr, this message translates to:
  /// **'Tüm yetişkinler için yılda bir önerilir.'**
  String get screeningAnnualCheckupRationale;

  /// No description provided for @screeningBloodPanelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık Kan Paneli'**
  String get screeningBloodPanelTitle;

  /// No description provided for @screeningBloodPanelRationale.
  ///
  /// In tr, this message translates to:
  /// **'Temel değerlerin takibi için yıllık kapsamlı kan tahlili.'**
  String get screeningBloodPanelRationale;

  /// No description provided for @screeningDentalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Diş Kontrolü'**
  String get screeningDentalTitle;

  /// No description provided for @screeningDentalRationale.
  ///
  /// In tr, this message translates to:
  /// **'Ağız sağlığı için 6 ayda bir önerilir.'**
  String get screeningDentalRationale;

  /// No description provided for @screeningEyeExamTitle.
  ///
  /// In tr, this message translates to:
  /// **'Göz Muayenesi'**
  String get screeningEyeExamTitle;

  /// No description provided for @screeningEyeExamRationale.
  ///
  /// In tr, this message translates to:
  /// **'Göz muayeneleri 1-2 yılda bir önerilir.'**
  String get screeningEyeExamRationale;

  /// No description provided for @screeningEyeExamRationaleSenior.
  ///
  /// In tr, this message translates to:
  /// **'60 yaş üstü yetişkinler için yıllık göz muayenesi önerilir.'**
  String get screeningEyeExamRationaleSenior;

  /// No description provided for @screeningBloodPressureTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tansiyon Ölçümü'**
  String get screeningBloodPressureTitle;

  /// No description provided for @screeningBloodPressureRationale.
  ///
  /// In tr, this message translates to:
  /// **'Tüm yetişkinler için düzenli tansiyon takibi önerilir.'**
  String get screeningBloodPressureRationale;

  /// No description provided for @screeningLipidPanelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Lipit Paneli'**
  String get screeningLipidPanelTitle;

  /// No description provided for @screeningLipidPanelRationale.
  ///
  /// In tr, this message translates to:
  /// **'40 yaş altı yetişkinler için 4-6 yılda bir lipit taraması.'**
  String get screeningLipidPanelRationale;

  /// No description provided for @screeningLipidPanelRationaleSenior.
  ///
  /// In tr, this message translates to:
  /// **'40 yaş üstü yetişkinler için yıllık lipit testi önerilir.'**
  String get screeningLipidPanelRationaleSenior;

  /// No description provided for @screeningDiabetesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Diyabet Taraması (HbA1c/Açlık Glukozu)'**
  String get screeningDiabetesTitle;

  /// No description provided for @screeningDiabetesRationale.
  ///
  /// In tr, this message translates to:
  /// **'35 yaş üstü yetişkinler için 3 yılda bir diyabet taraması önerilir.'**
  String get screeningDiabetesRationale;

  /// No description provided for @screeningColonTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kolorektal Kanser Taraması'**
  String get screeningColonTitle;

  /// No description provided for @screeningColonRationale.
  ///
  /// In tr, this message translates to:
  /// **'Kolorektal tarama 45 yaşından itibaren önerilir.'**
  String get screeningColonRationale;

  /// No description provided for @screeningSkinTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cilt Kanseri Taraması'**
  String get screeningSkinTitle;

  /// No description provided for @screeningSkinRationale.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık cilt muayenesi önerilir.'**
  String get screeningSkinRationale;

  /// No description provided for @healthAnalyticsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık analitiği için henüz yeterli veri yok. Egzersiz, uyku ve beslenme verilerinizi kaydetmeye başladıkça kişisel içgörüler burada görünecek.'**
  String get healthAnalyticsEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'ko',
    'pt',
    'ru',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
