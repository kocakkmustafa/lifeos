// LIFE-UI-05 — Varlıklar (liste, ayrıntı, ekleme geçidi), Yaşam merkezi ve
// Arama metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Kaynak: tuval Varlik1, Varlik5.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsVarlikA on LifeStrings {
  String _v(String t, String e) => tr ? t : e;

  // Varlıklar
  String get assetsHeroLabel => _v('Varlıkların', 'Your assets');
  String assetsUpcomingJobs(int n) => _v('Yaklaşan $n iş', '$n upcoming tasks');
  String get assetsNoUpcoming => _v('Yaklaşan iş yok', 'No upcoming tasks');
  String assetsNearestInDays(int days) => days <= 0
      ? _v('en yakını bugün', 'nearest is today')
      : _v('en yakını $days gün sonra', 'nearest in $days days');
  String get assetsEmptyNeutral => _v('Henüz varlık yok.', 'No assets yet.');
  String get assetsUpcomingBadge => _v('Yaklaşan', 'Upcoming');
  String assetsDueCount(int n) => _v('$n iş', '$n tasks');
  String assetsMileageLine(String km) => '$km km';

  // Ayrıntı
  String get assetsDetailUpcoming => _v('Yaklaşan', 'Upcoming');
  String get assetsDetailRecords => _v('Kayıtlar', 'Records');
  String get assetsDetailInfo => _v('Bilgiler', 'Details');
  String get assetsKvPurchaseDate => _v('Satın alma', 'Purchased');
  String get assetsKvPurchaseCost => _v('Satın alma tutarı', 'Purchase cost');
  String get assetsKvWarranty => _v('Garanti bitişi', 'Warranty ends');
  String get assetsKvInsurance => _v('Sigorta yenileme', 'Insurance renewal');
  String get assetsKvSerial => _v('Seri no', 'Serial no.');
  String get assetsKvMileage => _v('Kilometre', 'Mileage');
  String get assetsKvFuel => _v('Yakıt', 'Fuel');
  String get assetsInFinance => _v("Finans'a işlendi", 'Posted to Finance');
  String get assetsNotFound => _v('Varlık bulunamadı.', 'Asset not found.');

  // Ekleme / düzenleme geçidi (/assets/new, /assets/:id/edit)
  String get assetsGateTitle =>
      _v('Varlık ekleme ve düzenleme', 'Adding and editing assets');
  String get assetsGateBody => _v(
    'Varlıklar bu ekrandan eklenip düzenlenmez. Varlıklarını burada '
        'görürsün; bir şey sormak istersen sohbete geçebilirsin.',
    'Assets are not added or edited on this screen. You see them here; '
        'you can ask in chat if you have a question.',
  );

  // Yaşam merkezi
  String get lifeCenterHeroLabel =>
      _v('Günlük uyum · bugün', 'Daily alignment · today');
  String lifeCenterHeroOutOf(int score) => '$score / 100';
  String get lifeCenterAreas => _v('Alanlar', 'Areas');
  String get lifeCenterEntriesTitle =>
      _v('Bugünkü kayıtlar', "Today's entries");
  String get lifeCenterEntriesEmpty =>
      _v('Bugün için kayıt yok.', 'No entries for today.');
  String get lifeCenterLongTerm =>
      _v('Uzun vadeli hedeflerin için bugün', 'For your long-term goals today');
  String lifeCenterEntryCount(int n) => _v('$n kayıt', '$n entries');

  // Arama
  String get searchResultsHint =>
      _v('Aramak için yazmaya başla.', 'Start typing to search.');
  String searchResultCount(int n) => _v('$n sonuç', '$n results');
  String get searchRangeLabel => _v('Tarih aralığı', 'Date range');
}
