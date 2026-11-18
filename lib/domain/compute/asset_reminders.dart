/// v2 L5 — Varlıklar modülü SAF hatırlatma motoru.
///
/// `finance_reflection.dart` deseni: Flutter/drift/data bağımsız, top-level
/// saf fonksiyonlar; ne zaman "vadesi geldi" denileceği burada test edilir,
/// repository/servis yalnız çağırır. Dürüstlük ilkeleri:
/// - km-bazlı hatırlatma, kilometresi BİLİNMEYEN varlık için asla üretilmez
///   (uydurma uyarı yok).
/// - Süresi zaten geçmiş garanti için uyarı üretilmez (spam olmaz).
/// - Süresi geçmiş sigorta yenilemesi en fazla 90 gün gösterilir, sonrasında
///   sessizce düşer.
library;

/// Bir hatırlatma öğesinin aciliyeti.
enum AssetDueStatus { due, upcoming }

/// Hatırlatma motoruna giden varlık anlık görüntüsü. Tarihler burada zaten
/// [DateTime] — ISO string→DateTime çevrimi çağıran (repository/provider)
/// tarafından yapılır, bu dosyaya asla ham string girmez.
class AssetSnapshot {
  const AssetSnapshot({
    required this.id,
    required this.name,
    required this.kind,
    this.fuelType,
    this.mileageKm,
    this.warrantyUntil,
    this.insuranceRenewal,
  });

  final String id;
  final String name;
  final String kind;
  final String? fuelType;
  final double? mileageKm;
  final DateTime? warrantyUntil;
  final DateTime? insuranceRenewal;
}

/// Hatırlatma motoruna giden ham hatırlatma satırı.
class AssetReminderInput {
  const AssetReminderInput({
    required this.id,
    required this.assetId,
    required this.kind,
    this.title = '',
    this.dueDate,
    this.dueMileageKm,
  });

  final String id;
  final String assetId;
  final String kind;
  final String title;
  final DateTime? dueDate;
  final double? dueMileageKm;
}

/// Hesaplanmış, ekranda gösterilmeye hazır bir hatırlatma öğesi.
class AssetDueItem {
  const AssetDueItem({
    required this.assetId,
    required this.assetName,
    required this.reminderKind,
    required this.customTitle,
    required this.status,
    this.dueDate,
    this.dueInDays,
    this.dueMileageKm,
    this.kmRemaining,
  });

  final String assetId;
  final String assetName;

  /// 'warranty' | 'insurance' | reminder.kind
  final String reminderKind;
  final String customTitle;
  final AssetDueStatus status;
  final DateTime? dueDate;
  final int? dueInDays;
  final double? dueMileageKm;
  final double? kmRemaining;
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// [to] - [from] arası tam gün sayısı (saat bileşeni yok sayılır). Pozitif =
/// gelecek, negatif = geçmiş, 0 = bugün.
int _daysBetween(DateTime from, DateTime to) =>
    _dateOnly(to).difference(_dateOnly(from)).inDays;

/// Sigorta yenilemesi geçmişse en fazla kaç gün "hâlâ vadesi geldi" olarak
/// gösterilir — bundan eskisi listelenmez (dürüstlük: sonsuza kadar
/// "geçmiş vade" spam'i olmasın).
const _insuranceOverdueCapDays = 90;

/// Tüm varlıklar için aktif hatırlatmaları hesaplar: tarih-bazlı ve km-bazlı
/// hatırlatma satırları, artı her varlığın garanti/sigorta tarihinden
/// türetilen sentetik öğeler.
///
/// Kurallar:
/// - Tarih-bazlı reminder: dueDate ≤ now → due; now < dueDate ≤ now+window →
///   upcoming; ötesi listelenmez.
/// - Km-bazlı: varlığın mileageKm'i YOKSA üretilmez (bilinmeyen km ile uyarı
///   uydurulmaz). mileage ≥ dueMileageKm → due; kalan ≤ kmWindow → upcoming.
/// - Garanti (warrantyUntil): yalnız BİTMEDEN uyarır — kalan ≤ window →
///   upcoming, son gün (kalan 0) → due; geçmişse üretilmez (spam olmasın).
/// - Sigorta (insuranceRenewal): kalan ≤ window → upcoming; tarih geçtiyse
///   due olarak kalır ama en fazla [_insuranceOverdueCapDays] gün.
/// - Sıralama: due önce (en eski tarih/en aşılmış km başta), sonra upcoming
///   (yakın önce).
List<AssetDueItem> computeAssetDue({
  required DateTime now,
  required List<AssetSnapshot> assets,
  required List<AssetReminderInput> reminders,
  int dateWindowDays = 30,
  double kmWindow = 1000,
}) {
  final assetsById = {for (final a in assets) a.id: a};
  final items = <AssetDueItem>[];

  for (final r in reminders) {
    final asset = assetsById[r.assetId];
    if (asset == null) continue; // yetim hatırlatma — sessizce atla

    AssetDueStatus? dateStatus;
    int? dateDueInDays;
    if (r.dueDate != null) {
      final daysAhead = _daysBetween(now, r.dueDate!);
      if (daysAhead <= 0) {
        dateStatus = AssetDueStatus.due;
        dateDueInDays = daysAhead;
      } else if (daysAhead <= dateWindowDays) {
        dateStatus = AssetDueStatus.upcoming;
        dateDueInDays = daysAhead;
      }
    }

    AssetDueStatus? kmStatus;
    double? kmRemaining;
    if (r.dueMileageKm != null && asset.mileageKm != null) {
      final remaining = r.dueMileageKm! - asset.mileageKm!;
      if (remaining <= 0) {
        kmStatus = AssetDueStatus.due;
        kmRemaining = remaining;
      } else if (remaining <= kmWindow) {
        kmStatus = AssetDueStatus.upcoming;
        kmRemaining = remaining;
      }
    }

    if (dateStatus == null && kmStatus == null) continue;

    final combinedStatus =
        (dateStatus == AssetDueStatus.due || kmStatus == AssetDueStatus.due)
        ? AssetDueStatus.due
        : AssetDueStatus.upcoming;

    items.add(
      AssetDueItem(
        assetId: asset.id,
        assetName: asset.name,
        reminderKind: r.kind,
        customTitle: r.title,
        status: combinedStatus,
        dueDate: r.dueDate,
        dueInDays: dateDueInDays,
        dueMileageKm: r.dueMileageKm,
        kmRemaining: kmRemaining,
      ),
    );
  }

  // Garanti — yalnız bitmeden uyarır, geçmişse spam olmaz.
  for (final a in assets) {
    if (a.warrantyUntil == null) continue;
    final daysLeft = _daysBetween(now, a.warrantyUntil!);
    if (daysLeft < 0) continue; // süresi geçmiş
    if (daysLeft == 0) {
      items.add(
        AssetDueItem(
          assetId: a.id,
          assetName: a.name,
          reminderKind: 'warranty',
          customTitle: '',
          status: AssetDueStatus.due,
          dueDate: a.warrantyUntil,
          dueInDays: daysLeft,
        ),
      );
    } else if (daysLeft <= dateWindowDays) {
      items.add(
        AssetDueItem(
          assetId: a.id,
          assetName: a.name,
          reminderKind: 'warranty',
          customTitle: '',
          status: AssetDueStatus.upcoming,
          dueDate: a.warrantyUntil,
          dueInDays: daysLeft,
        ),
      );
    }
  }

  // Sigorta — geçmişse due kalır, ama en fazla _insuranceOverdueCapDays gün.
  for (final a in assets) {
    if (a.insuranceRenewal == null) continue;
    final daysLeft = _daysBetween(now, a.insuranceRenewal!);
    if (daysLeft > dateWindowDays) continue; // henüz çok uzak
    if (daysLeft < -_insuranceOverdueCapDays)
      continue; // çok eski, artık gösterme
    items.add(
      AssetDueItem(
        assetId: a.id,
        assetName: a.name,
        reminderKind: 'insurance',
        customTitle: '',
        status: daysLeft <= 0 ? AssetDueStatus.due : AssetDueStatus.upcoming,
        dueDate: a.insuranceRenewal,
        dueInDays: daysLeft,
      ),
    );
  }

  items.sort((a, b) {
    final statusCompare = a.status.index.compareTo(b.status.index);
    if (statusCompare != 0) return statusCompare;
    final aMetric = (a.dueInDays ?? a.kmRemaining ?? 0).toDouble();
    final bMetric = (b.dueInDays ?? b.kmRemaining ?? 0).toDouble();
    return aMetric.compareTo(bMetric);
  });

  return items;
}

/// Yakıt tipine göre önerilen periyodik bakım şablonu (aralık ay ve/veya km).
class MaintenanceTemplate {
  const MaintenanceTemplate({
    required this.kind,
    this.intervalMonths,
    this.intervalKm,
  });

  final String kind;
  final int? intervalMonths;
  final double? intervalKm;
}

/// EV-agnostik ilke: elektrikli araçlarda yağ değişimi YOKTUR. ICE/hibrit/
/// LPG/diğer/bilinmeyen için klasik bakım seti (yağ dahil) uygulanır.
List<MaintenanceTemplate> maintenanceTemplatesFor({required String? fuelType}) {
  if (fuelType == 'ev') {
    return const [
      MaintenanceTemplate(kind: 'battery_12v', intervalMonths: 12),
      MaintenanceTemplate(kind: 'tire_seasonal', intervalMonths: 6),
      MaintenanceTemplate(kind: 'brake_fluid', intervalMonths: 24),
      MaintenanceTemplate(kind: 'inspection', intervalMonths: 24),
    ];
  }
  return const [
    MaintenanceTemplate(
      kind: 'oil_change',
      intervalMonths: 12,
      intervalKm: 10000,
    ),
    MaintenanceTemplate(kind: 'tire_seasonal', intervalMonths: 6),
    MaintenanceTemplate(kind: 'brake_fluid', intervalMonths: 24),
    MaintenanceTemplate(kind: 'inspection', intervalMonths: 24),
  ];
}

/// Vade bildirimi anı: vade gününün sabahı [hour]:00 — `financeDueFireTime`
/// ile birebir aynı kural stili (v2 L4.5). O an geçtiyse ertesi sabah;
/// geçmişe bildirim kurulmaz.
DateTime assetDueFireTime({
  required DateTime now,
  required DateTime dueDate,
  int hour = 9,
}) {
  final at = DateTime(dueDate.year, dueDate.month, dueDate.day, hour);
  if (at.isAfter(now)) return at;
  final tomorrow = DateTime(
    now.year,
    now.month,
    now.day,
    hour,
  ).add(const Duration(days: 1));
  return tomorrow;
}
