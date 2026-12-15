// LIFE-UI-05 — Varlık-2/3/4 (Kategoriler, İzleyiciler, Arşiv, Silinmiş
// kayıtlar) ekran metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Kaynak: tuval Varlik2..Varlik4.
// Sohbet kategori/izleyici kurmaz ve kayıt düzeltmez: bu ekranlar yalnız
// "Sohbette sor" der (LifeStrings.chatAsk), hiçbir yetenek vaat etmez.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsVarlikB on LifeStrings {
  String _v(String t, String e) => tr ? t : e;

  // Kategoriler
  String get catIntro =>
      _v('Kayıtların hangi türde tutulduğu.', 'How your records are kept.');
  String get catEmpty => _v('Henüz kategori yok.', 'No categories yet.');
  String get catNoMatch => _v('Eşleşen kategori yok.', 'No matching category.');
  String get catLoadFailed =>
      _v('Kategoriler yüklenemedi.', 'Could not load categories.');
  String get catArchiveRow => _v('Arşiv', 'Archive');
  String catArchivedCount(int n) => _v('$n kategori', '$n categories');
  String get catBuiltIn => _v('Hazır', 'Built-in');
  String get catStateActive => _v('Etkin', 'Active');
  String get catStateArchived => _v('Arşivde', 'Archived');
  String get catSwitchLabel => _v('Etkin', 'Active');
  String get catNotFound => _v('Kategori bulunamadı.', 'Category not found.');

  // Kategori ayrıntısı
  String get catSettings => _v('Ayarlar', 'Settings');
  String get catType => _v('Tür', 'Type');
  String get catUnit => _v('Birim', 'Unit');
  String get catState => _v('Durum', 'Status');
  String get catEntryCount => _v('Kayıt sayısı', 'Records');
  String get catRange => _v('Dönem', 'Period');
  String get catRecords => _v('Kayıtlar', 'Records');
  String get catPlans => _v('Planlar', 'Plans');
  String get catNoEntries => _v('Henüz kayıt yok.', 'No records yet.');
  String get catNoPlans => _v('Henüz plan yok.', 'No plans yet.');
  String get catDelete => _v('Kategoriyi sil', 'Delete category');
  String get catSumLabel => _v('Toplam', 'Total');
  String get catAvgLabel => _v('Ortalama', 'Average');
  String get catRangeAll => _v('Tümü', 'All');
  String catRangeDays(int d) => _v('$d g', '$d d');

  // Arşivlenmiş kategoriler
  String get archivedIntro => _v(
    'Arşivdeki kategoriler gizlenir, geçmiş kayıtları durur.',
    'Archived categories are hidden; their past records stay.',
  );
  String get archivedEmpty =>
      _v('Arşivde kategori yok.', 'No archived categories.');
  String get undo => _v('Geri al', 'Undo');

  // İzleyiciler
  String get trkIntro =>
      _v('Takip ettiklerin ve hedeflerin.', 'What you track and your targets.');
  String get trkActive => _v('Etkin', 'Active');
  String get trkArchived => _v('Arşivde', 'Archived');
  String trkPinned(int n, int max) =>
      _v('Sabitlenenler · $n / $max', 'Pinned · $n / $max');
  String get trkOthers => _v('Diğer', 'Other');
  String get trkEmptyActive => _v('Henüz ölçüm yok.', 'No measurements yet.');
  String get trkEmptyArchived =>
      _v('Arşivde ölçüm yok.', 'No archived measurements.');
  String get trkMenu => _v('Seçenekler', 'Options');
  String get trkNotFound => _v('Ölçüm bulunamadı.', 'Measurement not found.');
  String get trkDeletedTitle => _v('Silinmiş kayıtlar', 'Deleted records');
  String get trkDeletedEmpty =>
      _v('Silinmiş kayıt yok.', 'No deleted records.');
  String get trkType => _v('Tür', 'Type');
  String get trkDirection => _v('Hedef yönü', 'Target direction');
  String get trkAggregation => _v('Toplama', 'Aggregation');
  String get trkTarget => _v('Hedef', 'Target');
  String get trkNoTarget => _v('Hedef yok', 'No target');
  String get trkRecords => _v('Kayıtlar', 'Records');
  String get trkNoEntries => _v('Henüz kayıt yok.', 'No records yet.');
  String get trkLoadFailed =>
      _v('Kayıtlar yüklenemedi.', 'Could not load records.');
}
