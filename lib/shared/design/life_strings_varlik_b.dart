// LIFE-UI-05 — Varlık-2/3/4 (Kategoriler, İzleyiciler, Arşiv, Silinmiş
// kayıtlar) ekran metinleri.
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları, 14 dil). Kaynak: tuval Varlik2..Varlik4.
// Sohbet kategori/izleyici kurmaz ve kayıt düzeltmez: bu ekranlar yalnız
// "Sohbette sor" der (LifeStrings.chatAsk), hiçbir yetenek vaat etmez.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsVarlikB on LifeStrings {
  // Kategoriler
  String get catIntro => l10n.lifeTextCatIntro;
  String get catEmpty => l10n.lifeTextCatEmpty;
  String get catNoMatch => l10n.lifeTextCatNoMatch;
  String get catLoadFailed => l10n.lifeTextCatLoadFailed;
  String get catArchiveRow => l10n.settingsRowArchiveTitle;
  String catArchivedCount(int n) => l10n.lifeTextCatArchivedCount(n);
  String get catBuiltIn => l10n.categoriesBuiltIn;
  String get catStateActive => l10n.trackersSegmentActive;
  String get catStateArchived => l10n.lifeTextCatStateArchived;
  String get catSwitchLabel => l10n.trackersSegmentActive;
  String get catNotFound => l10n.lifeTextCatNotFound;

  // Kategori ayrıntısı
  String get catSettings => l10n.settingsTopBarTitle;
  String get catType => l10n.onboardingFinanceAssetFieldType;
  String get catUnit => l10n.lifeUnit;
  String get catState => l10n.brainSettingsStatusLabel;
  String get catEntryCount => l10n.lifeTextCatEntryCount;

  String get catRecords => l10n.recordsPdfGroupRecords;
  String get catPlans => l10n.categoriesSectionPlans;
  String get catNoEntries => l10n.todayHydrationEmpty;
  String get catNoPlans => l10n.categoriesNoPlans;
  String get catDelete => l10n.lifeTextCatDelete;
  String get catSumLabel => l10n.categoriesSummaryTotal;
  String get catAvgLabel => l10n.lifeTrendAverage;
  String get catRangeAll => l10n.templatesDomainAll;
  String catRangeDays(int d) => l10n.lifeTextCatRangeDays(d);

  // Arşivlenmiş kategoriler
  String get archivedIntro => l10n.lifeTextArchivedIntro;
  String get archivedEmpty => l10n.lifeTextArchivedEmpty;
  String get undo => l10n.memoryAddedUndo;

  // İzleyiciler
  String get trkIntro => l10n.lifeTextTrkIntro;
  String get trkActive => l10n.trackersSegmentActive;
  String get trkArchived => l10n.lifeTextTrkArchived;
  String trkPinned(int n, int max) => l10n.lifeTextTrkPinned(n, max);
  String get trkOthers => l10n.aiReportReasonOther;
  String get trkEmptyActive => l10n.trackersEmptyActive;
  String get trkEmptyArchived => l10n.lifeTextTrkEmptyArchived;
  String get trkMenu => l10n.lifeTextTrkMenu;
  String get trkNotFound => l10n.educationTrackerDetailNotFound;
  String get trkDeletedTitle => l10n.lifeTextTrkDeletedTitle;
  String get trkDeletedEmpty => l10n.lifeTextTrkDeletedEmpty;
  String get trkType => l10n.onboardingFinanceAssetFieldType;
  String get trkDirection => l10n.trackersFieldTargetDirection;
  String get trkAggregation => l10n.trackersFieldAggregation;
  String get trkTarget => l10n.lifeTextTrkTarget;
  String get trkNoTarget => l10n.lifeTextTrkNoTarget;
  String get trkRecords => l10n.recordsPdfGroupRecords;
  String get trkNoEntries => l10n.todayHydrationEmpty;
  String get trkLoadFailed => l10n.lifeTextTrkLoadFailed;
}
