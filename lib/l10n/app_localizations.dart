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

  /// Uygulama başlığı
  ///
  /// In tr, this message translates to:
  /// **'LifeOS'**
  String get appTitle;

  /// Alt navigasyon — Ana Sayfa
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa'**
  String get navHome;

  /// Alt navigasyon — Bugün
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get navToday;

  /// Alt navigasyon — Günlük
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get navJournal;

  /// Alt navigasyon — Analiz
  ///
  /// In tr, this message translates to:
  /// **'Analiz'**
  String get navAnalytics;

  /// Alt navigasyon — Ayarlar
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get navSettings;

  /// Genel kaydet butonu
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// Genel iptal butonu
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancel;

  /// Genel sil butonu
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// Genel düzenle butonu
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get edit;

  /// Arama alanı ipucu metni
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get search;

  /// Yükleme durumu metni
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor...'**
  String get loading;

  /// Genel hata başlığı
  ///
  /// In tr, this message translates to:
  /// **'Hata'**
  String get error;

  /// Tekrar deneme butonu
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get retry;

  /// Onay butonu
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get confirm;

  /// Kapatma butonu
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// Ekleme butonu
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// Tamamlandı butonu
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get done;

  /// Boş durum metni
  ///
  /// In tr, this message translates to:
  /// **'Veri bulunamadı'**
  String get noData;

  /// Bugün etiketi
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// Dün etiketi
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get yesterday;

  /// Ruh hali etiketi
  ///
  /// In tr, this message translates to:
  /// **'Ruh Hali'**
  String get mood;

  /// Enerji seviyesi etiketi
  ///
  /// In tr, this message translates to:
  /// **'Enerji'**
  String get energy;

  /// Günlük check-in başlığı
  ///
  /// In tr, this message translates to:
  /// **'Check-in'**
  String get checkin;

  /// Günlük yansıma başlığı
  ///
  /// In tr, this message translates to:
  /// **'Yansıma'**
  String get reflection;

  /// Ruh hali sorusu
  ///
  /// In tr, this message translates to:
  /// **'Bugün nasıl hissediyorsun?'**
  String get howAreYou;

  /// Uyku modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get sleep;

  /// Egzersiz modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Egzersiz'**
  String get workout;

  /// Beslenme modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Beslenme'**
  String get nutrition;

  /// Hidrasyon modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Su Tüketimi'**
  String get hydration;

  /// Toparlanma modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Toparlanma'**
  String get recovery;

  /// Adım sayacı etiketi
  ///
  /// In tr, this message translates to:
  /// **'Adım'**
  String get steps;

  /// Kalori etiketi
  ///
  /// In tr, this message translates to:
  /// **'Kalori'**
  String get calories;

  /// Nabız etiketi
  ///
  /// In tr, this message translates to:
  /// **'Nabız'**
  String get heartRate;

  /// Gelir etiketi
  ///
  /// In tr, this message translates to:
  /// **'Gelir'**
  String get income;

  /// Gider etiketi
  ///
  /// In tr, this message translates to:
  /// **'Gider'**
  String get expense;

  /// Bütçe modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Bütçe'**
  String get budget;

  /// Net varlık etiketi
  ///
  /// In tr, this message translates to:
  /// **'Net Varlık'**
  String get netWorth;

  /// Borç etiketi
  ///
  /// In tr, this message translates to:
  /// **'Borç'**
  String get debt;

  /// Birikim etiketi
  ///
  /// In tr, this message translates to:
  /// **'Birikim'**
  String get savings;

  /// Yatırım etiketi
  ///
  /// In tr, this message translates to:
  /// **'Yatırım'**
  String get investment;

  /// Abonelik etiketi
  ///
  /// In tr, this message translates to:
  /// **'Abonelik'**
  String get subscription;

  /// Pomodoro zamanlayıcı başlığı
  ///
  /// In tr, this message translates to:
  /// **'Pomodoro'**
  String get pomodoro;

  /// Okuma takip etiketi
  ///
  /// In tr, this message translates to:
  /// **'Okuma'**
  String get reading;

  /// Kurs takip başlığı
  ///
  /// In tr, this message translates to:
  /// **'Kurslar'**
  String get courses;

  /// Flashcard modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Bilgi Kartları'**
  String get flashcards;

  /// Çalışma süresi etiketi
  ///
  /// In tr, this message translates to:
  /// **'Çalışma Süresi'**
  String get studyTime;

  /// Nefes egzersizi başlığı
  ///
  /// In tr, this message translates to:
  /// **'Nefes'**
  String get breathing;

  /// Şükran günlüğü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Şükran'**
  String get gratitude;

  /// Sosyal bağlantılar başlığı
  ///
  /// In tr, this message translates to:
  /// **'Sosyal'**
  String get social;

  /// Dijital detoks başlığı
  ///
  /// In tr, this message translates to:
  /// **'Dijital Detoks'**
  String get detox;

  /// Açık hava aktivitesi etiketi
  ///
  /// In tr, this message translates to:
  /// **'Açık Hava'**
  String get outdoor;

  /// Korelasyon analizi başlığı
  ///
  /// In tr, this message translates to:
  /// **'Korelasyon'**
  String get correlation;

  /// AI içgörüler başlığı
  ///
  /// In tr, this message translates to:
  /// **'İçgörüler'**
  String get insights;

  /// Trend analizi başlığı
  ///
  /// In tr, this message translates to:
  /// **'Trendler'**
  String get trends;

  /// Geçen yıl karşılaştırması etiketi
  ///
  /// In tr, this message translates to:
  /// **'Geçen Yıl'**
  String get yearAgo;

  /// Haftalık rapor başlığı
  ///
  /// In tr, this message translates to:
  /// **'Haftalık Rapor'**
  String get weeklyReport;

  /// Profil ayarları başlığı
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// Tema ayarı başlığı
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get theme;

  /// Bildirim ayarları başlığı
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notifications;

  /// Premium abonelik başlığı
  ///
  /// In tr, this message translates to:
  /// **'Premium'**
  String get premium;

  /// Veri dışa aktarma butonu
  ///
  /// In tr, this message translates to:
  /// **'Veriyi Dışa Aktar'**
  String get exportData;

  /// Dil seçimi başlığı
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// Uygulama hakkında başlığı
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get about;

  /// Gizlilik politikası başlığı
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik'**
  String get privacy;

  /// Hesap silme butonu
  ///
  /// In tr, this message translates to:
  /// **'Hesabı Sil'**
  String get deleteAccount;

  /// Alışkanlık modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlıklar'**
  String get habits;

  /// Hedef modülü başlığı
  ///
  /// In tr, this message translates to:
  /// **'Hedefler'**
  String get goals;

  /// AI yaşam puanı etiketi
  ///
  /// In tr, this message translates to:
  /// **'Yaşam Puanı'**
  String get lifeScore;

  /// Seri gün sayacı
  ///
  /// In tr, this message translates to:
  /// **'{count} gün seri'**
  String streakDays(int count);

  /// Karşılama mesajı
  ///
  /// In tr, this message translates to:
  /// **'Tekrar hoş geldin!'**
  String get welcomeBack;

  /// Onboarding başlığı
  ///
  /// In tr, this message translates to:
  /// **'LifeOS\'a Hoş Geldin'**
  String get onboardingTitle;

  /// Onboarding alt başlığı
  ///
  /// In tr, this message translates to:
  /// **'Yaşamını tek yerden yönet'**
  String get onboardingSubtitle;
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
