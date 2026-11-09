// LIFE-UX-04 — Gün Nehri metinleri.
//
// ARB'ye YAZILMAZ: 17 dosya maliyeti LIFE-UX-05 biletindedir. Bu dosya 05'te
// ARB'ye taşınır. Şimdilik TR varsayılan + EN yedek sabitleri.
import 'package:flutter/widgets.dart';

class NehirStrings {
  const NehirStrings._({
    required this.tabToday,
    required this.tabDiscover,
    required this.tabInsights,
    required this.tabMe,
    required this.zoomLabel,
    required this.zoomDay,
    required this.zoomWeek,
    required this.zoomMonth,
    required this.todayButton,
    required this.pickDate,
    required this.pastInfo,
    required this.futureInfo,
    required this.statusPlanned,
    required this.statusDetected,
    required this.statusConfirmed,
    required this.statusDone,
    required this.statusDevice,
    required this.statusSkipped,
    required this.statusPrefix,
    required this.complete,
    required this.skip,
    required this.groupUntimed,
    required this.emptyDay,
    required this.emptyDayHint,
    required this.emptyWeek,
    required this.loadError,
    required this.recordsUnit,
    required this.noRecords,
    required this.sourceManual,
    required this.sourceImport,
    required this.sourceHealth,
    required this.sourceCalendar,
    required this.sourcePhoto,
    required this.sourceAi,
    required this.sourcePrefix,
    required this.routineSource,
    required this.weekdaysShort,
    required this.weekdaysLong,
    required this.months,
    required this.askHint,
    required this.askButton,
    required this.askNothing,
    required this.detectedTitle,
    required this.detectedHint,
    required this.confirm,
    required this.reject,
    required this.edit,
    required this.dateLabel,
    required this.dateMissing,
    required this.amountLabel,
    required this.save,
    required this.cancel,
    required this.needsReview,
    required this.twinWarn,
    required this.twinAdd,
    required this.writeFailed,
    required this.editTitle,
    required this.pickDateShort,
    required this.areasTitle,
    required this.areaFinance,
    required this.areaHealth,
    required this.areaEducation,
    required this.areaLife,
    required this.areaAssets,
    required this.kindNames,
  });

  final String tabToday;
  final String tabDiscover;
  final String tabInsights;
  final String tabMe;
  final String zoomLabel;
  final String zoomDay;
  final String zoomWeek;
  final String zoomMonth;
  final String todayButton;
  final String pickDate;
  final String pastInfo;
  final String futureInfo;
  final String statusPlanned;
  final String statusDetected;
  final String statusConfirmed;
  final String statusDone;
  final String statusDevice;
  final String statusSkipped;
  final String statusPrefix;
  final String complete;
  final String skip;
  final String groupUntimed;
  final String emptyDay;
  final String emptyDayHint;
  final String emptyWeek;
  final String loadError;
  final String recordsUnit;
  final String noRecords;
  final String sourceManual;
  final String sourceImport;
  final String sourceHealth;
  final String sourceCalendar;
  final String sourcePhoto;
  final String sourceAi;
  final String sourcePrefix;
  final String routineSource;
  final List<String> weekdaysShort; // Pzt..Paz
  final List<String> weekdaysLong;
  final List<String> months;
  final String askHint;
  final String askButton;
  final String askNothing;
  final String detectedTitle;
  final String detectedHint;
  final String confirm;
  final String reject;
  final String edit;
  final String dateLabel;
  final String dateMissing;
  final String amountLabel;
  final String save;
  final String cancel;
  final String needsReview;
  final String twinWarn;
  final String twinAdd;
  final String writeFailed;
  final String editTitle;
  final String pickDateShort;
  final String areasTitle;
  final String areaFinance;
  final String areaHealth;
  final String areaEducation;
  final String areaLife;
  final String areaAssets;
  final List<String> kindNames; // CandidateKind.index sırası

  static const tr = NehirStrings._(
    tabToday: 'Bugün',
    tabDiscover: 'Keşfet',
    tabInsights: 'İçgörü',
    tabMe: 'Ben',
    zoomLabel: 'Görünüm',
    zoomDay: 'Gün',
    zoomWeek: 'Hafta',
    zoomMonth: 'Ay',
    todayButton: 'Bugün',
    pickDate: 'Tarihe git',
    pastInfo:
        'Geçmiş gün: yalnız görüntüleme. Tamamla/Atla bugün için açıktır.',
    futureInfo:
        'Gelecek gün: yalnız görüntüleme. Tamamla/Atla bugün için açıktır.',
    statusPlanned: 'Planlanan',
    statusDetected: 'Algılandı · onay bekliyor',
    statusConfirmed: 'Onaylı',
    statusDone: 'Gerçekleşen',
    statusDevice: 'Cihazdan',
    statusSkipped: 'Atlandı',
    statusPrefix: 'Durum',
    complete: 'Tamamla',
    skip: 'Atla',
    groupUntimed: 'Gün içi',
    emptyDay: 'Bu gün için kayıt yok',
    emptyDayHint:
        'Bir rutin eklediğinde ya da bir kaydı onayladığında burada görünür.',
    emptyWeek: 'Bu hafta kayıt yok',
    loadError: 'Kayıtlar okunamadı',
    recordsUnit: 'kayıt',
    noRecords: 'kayıt yok',
    sourceManual: 'Elle girildi',
    sourceImport: 'İçe aktarıldı',
    sourceHealth: 'Sağlık verisi',
    sourceCalendar: 'Takvim',
    sourcePhoto: 'Fotoğraf',
    sourceAi: 'Metinden ayrıştırıldı',
    sourcePrefix: 'Kaynak',
    routineSource: 'Rutin',
    weekdaysShort: ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
    weekdaysLong: [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ],
    months: [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ],
    askHint: 'Anlat: örn. "yarın 14.00 diş randevum var"',
    askButton: 'Anlat',
    askNothing: 'Anlaşılan bir kayıt bulunamadı',
    detectedTitle: 'Algılandı',
    detectedHint: 'Onay bekliyor. Onaylayana kadar kayıt sayılmaz.',
    confirm: 'Onayla',
    reject: 'Reddet',
    edit: 'Düzelt',
    dateLabel: 'Tarih',
    dateMissing: 'Tarih yok · seç',
    amountLabel: 'Tutar',
    save: 'Kaydet',
    cancel: 'Vazgeç',
    needsReview: 'Gözden geçir',
    twinWarn: 'Benzer bir kayıt zaten var.',
    twinAdd: 'Yine de ekle',
    writeFailed: 'Kaydedilemedi, tekrar dene.',
    editTitle: 'Bilgiyi düzelt',
    pickDateShort: 'Tarih seç',
    areasTitle: 'Alanlar',
    areaFinance: 'Finans',
    areaHealth: 'Sağlık',
    areaEducation: 'Eğitim ve İş',
    areaLife: 'Yaşam',
    areaAssets: 'Varlıklar',
    kindNames: [
      'Harcama',
      'Gelir',
      'Su',
      'Uyku',
      'Kafein',
      'Antrenman',
      'Adım',
      'Ruh hâli',
      'Fatura',
      'Randevu',
      'Garanti',
      'Dekont',
      'Bilinmiyor',
    ],
  );

  static const en = NehirStrings._(
    tabToday: 'Today',
    tabDiscover: 'Discover',
    tabInsights: 'Insights',
    tabMe: 'Me',
    zoomLabel: 'View',
    zoomDay: 'Day',
    zoomWeek: 'Week',
    zoomMonth: 'Month',
    todayButton: 'Today',
    pickDate: 'Go to date',
    pastInfo: 'Past day: view only. Complete/Skip is available for today.',
    futureInfo: 'Future day: view only. Complete/Skip is available for today.',
    statusPlanned: 'Planned',
    statusDetected: 'Detected · awaiting confirmation',
    statusConfirmed: 'Confirmed',
    statusDone: 'Done',
    statusDevice: 'From device',
    statusSkipped: 'Skipped',
    statusPrefix: 'Status',
    complete: 'Complete',
    skip: 'Skip',
    groupUntimed: 'Any time',
    emptyDay: 'Nothing recorded for this day',
    emptyDayHint:
        'It shows up here when you add a routine or confirm an entry.',
    emptyWeek: 'Nothing recorded this week',
    loadError: 'Could not read records',
    recordsUnit: 'records',
    noRecords: 'no records',
    sourceManual: 'Entered by you',
    sourceImport: 'Imported',
    sourceHealth: 'Health data',
    sourceCalendar: 'Calendar',
    sourcePhoto: 'Photo',
    sourceAi: 'Parsed from text',
    sourcePrefix: 'Source',
    routineSource: 'Routine',
    weekdaysShort: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    weekdaysLong: [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    months: [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    askHint: 'Tell me, e.g. "dentist appointment tomorrow"',
    askButton: 'Tell',
    askNothing: 'Nothing to record was understood',
    detectedTitle: 'Detected',
    detectedHint: 'Awaiting confirmation. Not a record until you confirm.',
    confirm: 'Confirm',
    reject: 'Reject',
    edit: 'Fix',
    dateLabel: 'Date',
    dateMissing: 'No date · pick',
    amountLabel: 'Amount',
    save: 'Save',
    cancel: 'Cancel',
    needsReview: 'Review',
    twinWarn: 'A similar record already exists.',
    twinAdd: 'Add anyway',
    writeFailed: 'Could not save, try again.',
    editTitle: 'Fix the details',
    pickDateShort: 'Pick date',
    areasTitle: 'Areas',
    areaFinance: 'Finance',
    areaHealth: 'Health',
    areaEducation: 'Education and work',
    areaLife: 'Life',
    areaAssets: 'Assets',
    kindNames: [
      'Expense',
      'Income',
      'Water',
      'Sleep',
      'Caffeine',
      'Workout',
      'Steps',
      'Mood',
      'Bill',
      'Appointment',
      'Warranty',
      'Receipt',
      'Unknown',
    ],
  );

  static NehirStrings forLocale(Locale locale) =>
      locale.languageCode == 'tr' ? tr : en;

  static NehirStrings of(BuildContext context) =>
      forLocale(Localizations.localeOf(context));

  /// "Pazartesi 9 Kasım 2026" / "Monday 9 November 2026".
  String dateTitle(DateTime d) =>
      '${weekdaysLong[d.weekday - 1]} ${d.day} ${months[d.month - 1]} ${d.year}';

  String monthTitle(DateTime d) => '${months[d.month - 1]} ${d.year}';
}
