/// Varlıklar modülü (v2 L5) — fiziksel varlık envanteri (araç, cihaz,
/// elektronik...), bakım/gider kayıtları ve hatırlatmalar.
///
/// DİKKAT İSİM ÇAKIŞMASI: Drift'te finansal `Assets` tablosu ZATEN VAR
/// (finance_tables.dart — portföy/yatırım varlığı). Bu modülün tabloları
/// çakışmayı önlemek için `PhysicalAssets` / `AssetMaintenanceRecords` /
/// `AssetReminders` olarak adlandırıldı.
library;

import 'package:lifeos/data/database/owned_rows.dart';
import 'package:drift/drift.dart';

/// Tek bir fiziksel varlık (araç, beyaz eşya, elektronik...).
@DataClassName('PhysicalAssetData')
class PhysicalAssets extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();
  TextColumn get name => text()();

  /// vehicle | appliance | electronics | other
  TextColumn get kind => text().withDefault(const Constant('vehicle'))();

  TextColumn get purchaseDate => text().nullable()(); // ISO yyyy-MM-dd
  RealColumn get purchaseCost => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get warrantyUntil => text().nullable()(); // ISO yyyy-MM-dd
  TextColumn get insuranceRenewal => text().nullable()(); // ISO yyyy-MM-dd
  TextColumn get serialNo => text().nullable()();
  TextColumn get make => text().nullable()();
  TextColumn get model => text().nullable()();
  IntColumn get modelYear => integer().nullable()();
  RealColumn get mileageKm => real().nullable()();

  /// gasoline | diesel | hybrid | ev | lpg | other
  TextColumn get fuelType => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bir varlığa bağlı bakım/gider kaydı (servis, yakıt, şarj, sigorta,
/// vergi, tamir, muayene...).
@DataClassName('AssetMaintenanceRecordData')
class AssetMaintenanceRecords extends Table {
  TextColumn get id => text()();
  TextColumn get assetId => text().references(PhysicalAssets, #id)();

  /// service | fuel | charge | insurance | tax | repair | inspection | other
  TextColumn get type => text()();
  RealColumn get amount => real().nullable()();
  TextColumn get date => text()(); // ISO yyyy-MM-dd
  RealColumn get odometerKm => real().nullable()();
  RealColumn get energyKwh => real().nullable()(); // EV şarj
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Finans köprüsü — yazılan FinanceTransactions.id; null = köprülenmedi.
  /// v2 L5.4 T15.
  TextColumn get financeTxId => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bir varlığa bağlı hatırlatma. NOT: garanti/sigorta hatırlatmaları SATIR
/// DEĞİL — [PhysicalAssets.warrantyUntil]/[PhysicalAssets.insuranceRenewal]
/// kolonlarından motor türetir (bkz. `lib/domain/compute/asset_reminders.dart`).
@DataClassName('AssetReminderData')
class AssetReminders extends Table {
  TextColumn get id => text()();
  TextColumn get assetId => text().references(PhysicalAssets, #id)();

  /// oil_change | inspection | tire_seasonal | battery_12v | brake_fluid |
  /// service | custom — makine anahtarı; UI l10n'u kind'dan çözer, DB'de
  /// LOKALİZE METİN SAKLANMAZ (v2 L4 registry dersi).
  TextColumn get kind => text().withDefault(const Constant('custom'))();

  /// Yalnız 'custom' için kullanıcı metni.
  TextColumn get title => text().withDefault(const Constant(''))();

  TextColumn get dueDate => text().nullable()(); // ISO yyyy-MM-dd — tarih-bazlı
  RealColumn get dueMileageKm => real().nullable()(); // km-bazlı

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
