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
    Locale('tr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'LifeOS'**
  String get appTitle;

  /// No description provided for @dashboard.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa'**
  String get dashboard;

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

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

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

  /// No description provided for @aiCompanion.
  ///
  /// In tr, this message translates to:
  /// **'AI Asistan'**
  String get aiCompanion;

  /// No description provided for @zReport.
  ///
  /// In tr, this message translates to:
  /// **'Z-Raporu'**
  String get zReport;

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

  /// No description provided for @goodMorning.
  ///
  /// In tr, this message translates to:
  /// **'Günaydın'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In tr, this message translates to:
  /// **'İyi Günler'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In tr, this message translates to:
  /// **'İyi Akşamlar'**
  String get goodEvening;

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

  /// No description provided for @noData.
  ///
  /// In tr, this message translates to:
  /// **'Veri bulunamadı'**
  String get noData;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get retry;

  /// No description provided for @letsStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get letsStart;

  /// No description provided for @dailySummary.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Özet'**
  String get dailySummary;

  /// No description provided for @weeklyReport.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık Rapor'**
  String get weeklyReport;

  /// No description provided for @notifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notifications;

  /// No description provided for @darkMode.
  ///
  /// In tr, this message translates to:
  /// **'Karanlık Mod'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @dataSync.
  ///
  /// In tr, this message translates to:
  /// **'Veri Senkronizasyonu'**
  String get dataSync;

  /// No description provided for @privacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik'**
  String get privacy;

  /// No description provided for @about.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get about;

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

  /// No description provided for @productsLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Ürünler yüklenirken bir hata oluştu.'**
  String get productsLoadError;

  /// No description provided for @continueFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz ile Devam Et'**
  String get continueFree;

  /// No description provided for @startSubscription.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliği Başlat'**
  String get startSubscription;

  /// No description provided for @premiumTagline.
  ///
  /// In tr, this message translates to:
  /// **'Yaşamının her alanını birbirine bağlayan, AI destekli kişisel mentor.'**
  String get premiumTagline;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı sil?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu kaydı silmek istediğinden emin misin?'**
  String get deleteEntryConfirm;

  /// No description provided for @noVehiclesYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz araç eklemediniz'**
  String get noVehiclesYet;

  /// No description provided for @addVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç Ekle'**
  String get addVehicle;

  /// No description provided for @vehicleMaintenanceTip.
  ///
  /// In tr, this message translates to:
  /// **'Aracınızın bakım tarihi yaklaşıyor. Randevu almayı unutmayın!'**
  String get vehicleMaintenanceTip;

  /// No description provided for @invalidNumber.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen geçerli bir sayı gir'**
  String get invalidNumber;

  /// No description provided for @noSubscriptionsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz abonelik eklenmemiş'**
  String get noSubscriptionsYet;

  /// No description provided for @addSubscriptionHint.
  ///
  /// In tr, this message translates to:
  /// **'Sağ üstteki + butonuyla ekleyin'**
  String get addSubscriptionHint;

  /// No description provided for @pleaseEnterSubscriptionName.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen abonelik adını girin'**
  String get pleaseEnterSubscriptionName;

  /// No description provided for @pleaseEnterValidAmount.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen geçerli bir tutar girin'**
  String get pleaseEnterValidAmount;

  /// No description provided for @pleaseSelectCategory.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen bir kategori seçin'**
  String get pleaseSelectCategory;

  /// No description provided for @searchMemoryFragments.
  ///
  /// In tr, this message translates to:
  /// **'Bellek parçalarında ara…'**
  String get searchMemoryFragments;

  /// No description provided for @biologicalAge.
  ///
  /// In tr, this message translates to:
  /// **'Biyolojik Yaş'**
  String get biologicalAge;

  /// No description provided for @lifeEnergyScore.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam Enerjisi'**
  String get lifeEnergyScore;

  /// No description provided for @mentorPersona.
  ///
  /// In tr, this message translates to:
  /// **'Mentor Karakteri'**
  String get mentorPersona;

  /// No description provided for @mentorCalm.
  ///
  /// In tr, this message translates to:
  /// **'Sakin Koç'**
  String get mentorCalm;

  /// No description provided for @mentorTough.
  ///
  /// In tr, this message translates to:
  /// **'Sert Koç'**
  String get mentorTough;

  /// No description provided for @mentorStoic.
  ///
  /// In tr, this message translates to:
  /// **'Stoik Bilge'**
  String get mentorStoic;

  /// No description provided for @explainScore.
  ///
  /// In tr, this message translates to:
  /// **'Bu skor nasıl hesaplandı?'**
  String get explainScore;

  /// No description provided for @lifetimeAccess.
  ///
  /// In tr, this message translates to:
  /// **'Ömür Boyu'**
  String get lifetimeAccess;

  /// No description provided for @oneTimePayment.
  ///
  /// In tr, this message translates to:
  /// **'Tek seferlik ödeme'**
  String get oneTimePayment;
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
        'tr'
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
      'that was used.');
}
