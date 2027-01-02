import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/thing_rows.dart';
import 'package:lifeos/data/repositories/write/asset_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/sources/thing_costs_source.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart'
    show StoryHistoryIndexes;

/// Varlıklar modülü (v2 L5) — fiziksel varlık envanteri, bakım/gider
/// kayıtları ve hatırlatmalar için Drift-destekli okuma/yazma. Deletes
/// SOFT'tur (`deletedAt`) — ham kullanıcı verisi asla hard-delete edilmez
/// (mimari değişmez #2). `upsertAsset`/`upsertReminder` var olan satırı
/// güncellerken `createdAt`'i EZMEZ (v2 L4 `advanceSubscription` dersi):
/// insertOrReplace'ten önce mevcut satır çekilir.
class AssetsRepository {
  AssetsRepository(this._db)
    : _rows = ThingRows(_db),
      _writes = AssetWrites(_db);

  final AppDatabase _db;

  /// The rows of the person using the app, from the store that counts for
  /// them (L2-229).
  final ThingRows _rows;

  /// L2-042: every write goes through the write gate (owner taken once).
  /// An id of another person is never overwritten ([NotOwnedRecord]).
  final AssetWrites _writes;
  final _uuid = const Uuid();

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ── Assets ───────────────────────────────────────────────
  Future<List<PhysicalAssetData>> getAssets() =>
      _rows.things(OwnerAtWrite.now(), byName: true);

  Future<PhysicalAssetData?> getAsset(String id) =>
      _rows.thing(OwnerAtWrite.now(), id);

  /// Var olan bir kaydı günceller (id verilirse) ya da yeni oluşturur.
  /// Döndürülen değer kullanılan/oluşturulan satırın id'sidir.
  Future<String> upsertAsset({
    String? id,
    required String name,
    required String kind,
    String? purchaseDate,
    double? purchaseCost,
    String currency = 'USD',
    String? warrantyUntil,
    String? insuranceRenewal,
    String? serialNo,
    String? make,
    String? model,
    int? modelYear,
    double? mileageKm,
    String? fuelType,
  }) async {
    final now = DateTime.now().toUtc();
    final resolvedId = id ?? _uuid.v4();
    // createdAt'i ezmemek için mevcut satır yazımın içinde okunur.
    await _writes.upsertAsset(
      OwnerAtWrite.now(),
      PhysicalAssetsCompanion.insert(
        id: resolvedId,
        name: name,
        kind: Value(kind),
        purchaseDate: Value(purchaseDate),
        purchaseCost: Value(purchaseCost),
        currency: Value(currency),
        warrantyUntil: Value(warrantyUntil),
        insuranceRenewal: Value(insuranceRenewal),
        serialNo: Value(serialNo),
        make: Value(make),
        model: Value(model),
        modelYear: Value(modelYear),
        mileageKm: Value(mileageKm),
        fuelType: Value(fuelType),
        createdAt: now,
        updatedAt: now,
      ),
      op: id == null ? WriteOp.create : WriteOp.update,
    );
    return resolvedId;
  }

  /// Varlığı ve ona bağlı tüm bakım kayıtları + hatırlatmaları kaskad
  /// soft-delete eder (T15 silme-senkron zemini).
  Future<void> softDeleteAsset(String id) async {
    await _writes.softDeleteAsset(
      OwnerAtWrite.now(),
      id,
      DateTime.now().toUtc(),
    );
  }

  Future<void> updateMileage(String id, double km) async {
    await _writes.updateAsset(
      OwnerAtWrite.now(),
      id,
      PhysicalAssetsCompanion(
        mileageKm: Value(km),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  /// L2-067: the costs told of a thing, from the store the things are in.
  ThingCostsSource get storyCosts =>
      ThingCostsSource(_db, () => StoryHistoryIndexes.current);

  // ── Maintenance records ──────────────────────────────────
  Future<List<AssetMaintenanceRecordData>> getRecords(String assetId) =>
      _rows.servicesOf(OwnerAtWrite.now(), assetId);

  /// Yeni bir bakım/gider kaydı ekler; oluşan id'yi döndürür.
  Future<String> insertRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    double? energyKwh,
    String note = '',
    String? financeTxId,
  }) async {
    final now = DateTime.now().toUtc();
    final id = _uuid.v4();
    final written = await _writes.insertRecord(
      OwnerAtWrite.now(),
      AssetMaintenanceRecordsCompanion.insert(
        id: id,
        assetId: assetId,
        type: type,
        amount: Value(amount),
        date: _iso(date),
        odometerKm: Value(odometerKm),
        energyKwh: Value(energyKwh),
        note: Value(note),
        financeTxId: Value(financeTxId),
        createdAt: now,
        updatedAt: now,
      ),
    );
    // The asset is not one of the person using the app: nothing written.
    if (!written) throw const NotOwnedRecord();
    return id;
  }

  /// Adds a record read from a file. False: the record store cannot hold it;
  /// it is kept in the old store and no screen shows it (L2-229).
  Future<bool> insertImportedRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  }) => _writes.insertOrKeepRecord(
    OwnerAtWrite.now(),
    _imported(assetId, type, amount, date, odometerKm, note),
  );

  /// Whether [insertImportedRecord] would add such a record.
  Future<bool> takesImported({
    required String assetId,
    double? amount,
    required DateTime date,
    double? odometerKm,
  }) async =>
      await _writes.recordRefusal(
        OwnerAtWrite.now(),
        _imported(assetId, 'other', amount, date, odometerKm, ''),
      ) ==
      null;

  AssetMaintenanceRecordsCompanion _imported(
    String assetId,
    String type,
    double? amount,
    DateTime date,
    double? odometerKm,
    String note,
  ) {
    final now = DateTime.now().toUtc();
    return AssetMaintenanceRecordsCompanion.insert(
      id: _uuid.v4(),
      assetId: assetId,
      type: type,
      amount: Value(amount),
      date: _iso(date),
      odometerKm: Value(odometerKm),
      note: Value(note),
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Kaydı soft-delete eder; köprü temizliği için silinen satırın
  /// `financeTxId`'sini döndürür (null olabilir).
  Future<String?> softDeleteRecord(String id) async {
    final before = await _writes.updateRecord(
      OwnerAtWrite.now(),
      id,
      AssetMaintenanceRecordsCompanion(
        deletedAt: Value(DateTime.now().toUtc()),
      ),
      op: WriteOp.delete,
    );
    return before?.financeTxId;
  }

  Future<void> setRecordFinanceTx(String recordId, String? txId) async {
    await _writes.updateRecord(
      OwnerAtWrite.now(),
      recordId,
      AssetMaintenanceRecordsCompanion(
        financeTxId: Value(txId),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  // ── Reminders ────────────────────────────────────────────
  Future<List<AssetReminderData>> getReminders(String assetId) =>
      _rows.reminders(OwnerAtWrite.now(), of: assetId);

  Future<String> upsertReminder({
    String? id,
    required String assetId,
    String kind = 'custom',
    String title = '',
    String? dueDate,
    double? dueMileageKm,
  }) async {
    final now = DateTime.now().toUtc();
    final resolvedId = id ?? _uuid.v4();
    await _writes.upsertReminder(
      OwnerAtWrite.now(),
      AssetRemindersCompanion.insert(
        id: resolvedId,
        assetId: assetId,
        kind: Value(kind),
        title: Value(title),
        dueDate: Value(dueDate),
        dueMileageKm: Value(dueMileageKm),
        createdAt: now,
        updatedAt: now,
      ),
      op: id == null ? WriteOp.create : WriteOp.update,
    );
    return resolvedId;
  }

  Future<void> softDeleteReminder(String id) async {
    await _writes.updateReminder(
      OwnerAtWrite.now(),
      id,
      AssetRemindersCompanion(deletedAt: Value(DateTime.now().toUtc())),
      op: WriteOp.delete,
    );
  }

  /// v2 L5 WP2 — varlığın yakıt tipine göre önerilen bakım şablonlarından
  /// (`maintenanceTemplatesFor`) aktif hatırlatma satırları üretir.
  ///
  /// İDEMPOTENT: varlıkta aynı `kind`'lı aktif bir reminder zaten varsa o
  /// şablon atlanır (tekrar tekrar "yağ değişimi" satırı üremez). Her
  /// şablon için tarih ve/veya km vadesi üretilir; ikisi de üretilemiyorsa
  /// (km şablonu var ama varlığın km'si bilinmiyorsa) o şablon atlanır —
  /// uydurma vade yok.
  Future<void> applyMaintenanceTemplates(
    String assetId, {
    DateTime? now,
  }) async {
    final effectiveNow = now ?? DateTime.now();
    final asset = await getAsset(assetId);
    if (asset == null) return;

    final existingKinds = (await getReminders(
      assetId,
    )).map((r) => r.kind).toSet();

    for (final tpl in maintenanceTemplatesFor(fuelType: asset.fuelType)) {
      if (existingKinds.contains(tpl.kind)) continue;

      String? dueDate;
      if (tpl.intervalMonths != null) {
        // Ay ekleme: DateTime(y, m+k, d) yaklaşımı — ay-sonu hassasiyeti
        // (ör. 31 Ocak + 1 ay) burada kritik değil, Dart bunu otomatik
        // taşırıp bir sonraki ayın ilk günlerine yuvarlar.
        final due = DateTime(
          effectiveNow.year,
          effectiveNow.month + tpl.intervalMonths!,
          effectiveNow.day,
        );
        dueDate = _iso(due);
      }

      double? dueMileageKm;
      if (tpl.intervalKm != null && asset.mileageKm != null) {
        dueMileageKm = asset.mileageKm! + tpl.intervalKm!;
      }

      if (dueDate == null && dueMileageKm == null) continue;

      await upsertReminder(
        assetId: assetId,
        kind: tpl.kind,
        dueDate: dueDate,
        dueMileageKm: dueMileageKm,
      );
    }
  }

  Future<List<AssetReminderData>> getAllActiveReminders() =>
      _rows.reminders(OwnerAtWrite.now());

  /// Aktif hatırlatmaların `dueDate`'i + tüm varlıkların `insuranceRenewal`
  /// ve `warrantyUntil` değerleri arasından [now]'dan SONRAKİ en yakın
  /// tarih (yoksa null; bildirim kurulumu için).
  Future<DateTime?> nearestDueDate({required DateTime now}) async {
    final candidates = <DateTime>[];

    final reminders = await getAllActiveReminders();
    for (final r in reminders) {
      if (r.dueDate == null) continue;
      final parsed = DateTime.tryParse(r.dueDate!);
      if (parsed != null) candidates.add(parsed);
    }

    final assets = await getAssets();
    for (final a in assets) {
      if (a.warrantyUntil != null) {
        final parsed = DateTime.tryParse(a.warrantyUntil!);
        if (parsed != null) candidates.add(parsed);
      }
      if (a.insuranceRenewal != null) {
        final parsed = DateTime.tryParse(a.insuranceRenewal!);
        if (parsed != null) candidates.add(parsed);
      }
    }

    final future = candidates.where((d) => d.isAfter(now)).toList()..sort();
    return future.isEmpty ? null : future.first;
  }
}

final assetsRepositoryProvider = Provider<AssetsRepository>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  return AssetsRepository(ref.watch(appDatabaseProvider));
});

final assetsListProvider = FutureProvider.autoDispose<List<PhysicalAssetData>>((
  ref,
) {
  return ref.watch(assetsRepositoryProvider).getAssets();
});

/// Bir varlığın detay ekranı için birleşik görünüm: varlık + bakım kayıtları
/// + hatırlatmaları.
class AssetDetailView {
  const AssetDetailView({
    required this.asset,
    required this.records,
    required this.reminders,
    this.costs = const [],
    this.currency,
  });

  final PhysicalAssetData asset;
  final List<AssetMaintenanceRecordData> records;
  final List<AssetReminderData> reminders;

  /// L2-067: the movements told of this thing in a story.
  final List<ThingCost> costs;

  /// The currency the person chose; null when none was.
  final String? currency;
}

final assetDetailProvider = FutureProvider.autoDispose
    .family<AssetDetailView?, String>((ref, assetId) async {
      final repo = ref.watch(assetsRepositoryProvider);
      final asset = await repo.getAsset(assetId);
      if (asset == null) return null;
      final records = await repo.getRecords(assetId);
      final reminders = await repo.getReminders(assetId);
      var told = const <ThingCost>[];
      String? currency;
      try {
        final source = ref.watch(thingCostsProvider);
        told = await source.of(assetId);
        if (told.isNotEmpty ||
            asset.purchaseCost != null ||
            records.any((r) => r.amount != null)) {
          currency = await source.currency();
        }
      } on Object {
        // The thing and its own records stay readable without them.
      }
      return AssetDetailView(
        asset: asset,
        records: records,
        reminders: reminders,
        currency: currency,
        costs: [
          // A maintenance record that already carries its movement shows it.
          for (final c in told)
            if (!records.any((r) => r.financeTxId == c.id)) c,
        ],
      );
    });

/// The costs a story linked to a thing.
final thingCostsProvider = Provider<ThingCostsSource>(
  (ref) => ref.watch(assetsRepositoryProvider).storyCosts,
);

/// v2 L5 — tüm varlıklar için hesaplanmış hatırlatma/vade listesi. Ham
/// ISO string→DateTime çevrimi burada yapılır; SAF motor
/// (`computeAssetDue`) yalnız [DateTime] görür.
final assetDueItemsProvider = FutureProvider.autoDispose<List<AssetDueItem>>((
  ref,
) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(assetsRepositoryProvider);
  final assets = await repo.getAssets();
  final reminders = await repo.getAllActiveReminders();
  // Its distance waits for a choice: nothing is due by it until then.
  final open = await leftOutOf(ref, 'thing');

  final snapshots = assets
      .map(
        (a) => AssetSnapshot(
          id: a.id,
          name: a.name,
          kind: a.kind,
          fuelType: a.fuelType,
          mileageKm: open.contains(a.id) ? null : a.mileageKm,
          warrantyUntil: a.warrantyUntil != null
              ? DateTime.tryParse(a.warrantyUntil!)
              : null,
          insuranceRenewal: a.insuranceRenewal != null
              ? DateTime.tryParse(a.insuranceRenewal!)
              : null,
        ),
      )
      .toList();

  final reminderInputs = reminders
      .map(
        (r) => AssetReminderInput(
          id: r.id,
          assetId: r.assetId,
          kind: r.kind,
          title: r.title,
          dueDate: r.dueDate != null ? DateTime.tryParse(r.dueDate!) : null,
          dueMileageKm: r.dueMileageKm,
        ),
      )
      .toList();

  return computeAssetDue(
    now: DateTime.now(),
    assets: snapshots,
    reminders: reminderInputs,
  );
});
