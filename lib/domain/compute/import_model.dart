/// v2 L6 — import ara modeli (parser ↔ apply sözleşmesi).
///
/// Parser'lar (Fuelio/Drivvo/Daylio/Loop/generic CSV) ham dosyayı bu tipe
/// çevirir; apply-servisi yalnız bu tipi tanır — iki taraf birbirinden
/// bağımsız test edilir (T14). SAF Dart: drift/data/flutter importu YASAK
/// (tool/architecture_check.sh).
library;

/// Bir import satırının hedef türü. Hedef yüzeyler (tek-yazar yolları):
/// finance* → FinanceEntryService · mood → MoodBrainController.submitMoodOnly
/// · fuel/cost → AssetsRepository.insertRecord · habitCheck → RoutineLogs.
enum ImportRowKind {
  financeExpense,
  financeIncome,
  mood,
  fuelRecord,
  costRecord,
  habitCheck,
}

/// Tek bir uygulanabilir satır. Alanların hangileri dolu olacağı [kind]'a
/// bağlıdır; parser DOĞRULANMIŞ değer üretir (belirsiz satır buraya gelmez,
/// [ImportParseReport.errors]'a düşer — uydurma değer YAZILMAZ).
class ImportRow {
  const ImportRow({
    required this.kind,
    required this.date,
    required this.sourceLine,
    this.amount,
    this.mood,
    this.note,
    this.category,
    this.odometerKm,
    this.habitName,
    this.habitDone,
    this.recordType,
  });

  final ImportRowKind kind;

  /// Satırın gün hassasiyetli tarihi (saat bileşeni önemsiz).
  final DateTime date;

  /// Kaynak dosyadaki 1-tabanlı satır numarası (hata/önizleme izi).
  final int sourceLine;

  /// finance*: tutar · fuelRecord/costRecord: maliyet (yoksa null).
  final double? amount;

  /// mood: 1-5 ölçeği (Daylio etiketleri parser'da eşlenir).
  final int? mood;

  /// Serbest not (yakıt litresi gibi şemasız ayrıntılar da buraya gömülür —
  /// AssetMaintenanceRecords'ta litre kolonu yok, veri KAYBOLMAZ).
  final String? note;

  /// finance*: kaynak dosyadaki ham kategori metni (UI eşleme/geçirme kararı
  /// uygulama katmanında — parser çeviri YAPMAZ).
  final String? category;

  /// fuelRecord: km sayacı.
  final double? odometerKm;

  /// habitCheck: kaynak dosyadaki alışkanlık adı (hedef rutine UI'da eşlenir).
  final String? habitName;

  /// habitCheck: true = yapıldı; false = bilinçli atlama (Loop skip).
  final bool? habitDone;

  /// fuelRecord/costRecord: AssetMaintenanceRecords.type anahtarı
  /// (fuel | service | insurance | tax | repair | inspection | other).
  final String? recordType;
}

/// Satır bazlı parse hatası — dosya reddedilmez, satır raporlanır (dürüst
/// kısmi-import: kullanıcı neyin okunAMAdığını görür).
class ImportRowError {
  const ImportRowError({required this.line, required this.reason, this.detail});
  final int line;

  /// Makine-okunur neden anahtarı (UI l10n'a çevirir):
  /// badDate | badNumber | missingField | unknownMood | emptyRow |
  /// tooFewColumns | ambiguousNumber
  final String reason;

  /// Opsiyonel ham bağlam (mühür P1-2/P1-3) — ör. unknownMood için ham mood
  /// etiketi, ambiguousNumber için ham sayı metni. UI bunu kullanıcıya
  /// gösterebilir (ör. mood-eşleme aşamasında etiket adı) veya yalnız
  /// hata satırında görüntüleyebilir. Yalnız bazı reason'larda doludur.
  final String? detail;
}

/// Bir dosyanın parse sonucu: uygulanabilir satırlar + satır hataları.
class ImportParseReport {
  const ImportParseReport({
    required this.format,
    required this.rows,
    required this.errors,
    this.warnings = const [],
  });

  /// Algılanan/seçilen format anahtarı:
  /// fuelio | drivvo | daylio | loopHabits | genericFinance
  final String format;
  final List<ImportRow> rows;
  final List<ImportRowError> errors;

  /// Format-düzeyi uyarı anahtarları (ör. bilinmeyen bölüm atlandı).
  final List<String> warnings;
}
