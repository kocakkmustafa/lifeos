// LIFE-UI-05 — Varlıklar (liste, ayrıntı, ekleme geçidi), Yaşam merkezi ve
// Arama metinleri.
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları, 14 dil). Kaynak: tuval Varlik1, Varlik5.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsVarlikA on LifeStrings {
  // Varlıklar
  String get assetsHeroLabel => l10n.lifeTextAssetsHeroLabel;
  String assetsUpcomingJobs(int n) => l10n.lifeTextAssetsUpcomingJobs(n);
  String get assetsNoUpcoming => l10n.lifeTextAssetsNoUpcoming;
  String assetsNearestInDays(int days) => days <= 0
      ? l10n.lifeTextAssetsNearestToday
      : l10n.lifeTextAssetsNearestInDays(days);
  String get assetsEmptyNeutral => l10n.lifeTextAssetsEmptyNeutral;

  String assetsDueCount(int n) => l10n.lifeTextAssetsDueCount(n);
  String assetsMileageLine(String km) => '$km km';

  // Ayrıntı
  String get assetsDetailUpcoming => l10n.healthTimelineUpcoming;
  String get assetsDetailRecords => l10n.recordsPdfGroupRecords;
  String get assetsDetailInfo => l10n.lifeTextAssetsDetailInfo;
  String get assetsKvPurchaseDate => l10n.lifeTextAssetsKvPurchaseDate;
  String get assetsKvPurchaseCost => l10n.lifeTextAssetsKvPurchaseCost;
  String get assetsKvWarranty => l10n.lifeTextAssetsKvWarranty;
  String get assetsKvInsurance => l10n.assetsReminderInsurance;
  String get assetsKvSerial => l10n.lifeTextAssetsKvSerial;
  String get assetsKvMileage => l10n.lifeTextAssetsKvMileage;
  String get assetsKvFuel => l10n.miscVehiclePillFuel;
  String get assetsInFinance => l10n.lifeTextAssetsInFinance;
  String get assetsNotFound => l10n.lifeTextAssetsNotFound;

  // Ekleme / düzenleme geçidi (/assets/new, /assets/:id/edit)
  String get assetsGateTitle => l10n.lifeTextAssetsGateTitle;
  String get assetsGateBody => l10n.lifeTextAssetsGateBody;

  // Yaşam merkezi
  String get lifeCenterHeroLabel => l10n.lifeTextLifeCenterHeroLabel;
  String lifeCenterHeroOutOf(int score) => '$score / 100';
  String get lifeCenterAreas => l10n.nehirAreasTitle;
  String get lifeCenterEntriesTitle => l10n.lifeTextLifeCenterEntriesTitle;
  String get lifeCenterEntriesEmpty => l10n.lifeTextLifeCenterEntriesEmpty;

  String lifeCenterEntryCount(int n) => l10n.lifeTextLifeCenterEntryCount(n);

  // Arama

  String searchResultCount(int n) => l10n.lifeTextSearchResultCount(n);
}
