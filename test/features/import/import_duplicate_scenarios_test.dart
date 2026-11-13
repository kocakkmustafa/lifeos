// LIFE-P1-01 dilim 1 — içe aktarmada "20 çift kayıt senaryosu".
//
// Zincir UÇTAN UCA (UI'sız, in-memory Drift): gerçek parser → gerçek
// ImportApplyService.planImport/apply → gerçek DriftImportDedupSource →
// gerçek Drift tabloları (FinanceTransactions, AssetMaintenanceRecords,
// RoutineLogs). Tek test çifti: finans sink'i FinanceEntryService yerine
// aynı tabloya doğrudan yazar (FinanceEntryService Hive+Riverpod ister) ve
// mood sink'i submitMoodOnly'nin "gün başına tek hücre, üzerine yaz"
// semantiğini bir haritayla taklit eder. Tekilleştirme kararı sink'te DEĞİL
// planImport/dedup katmanında verildiği için senaryolar gerçek davranışı sınar.
//
// Katmanlar (koddan çıkarım — bkz. ADR-0009):
//  * FinanceTransactions'ta sourceRef/parmak izi/UNIQUE YOK; içe aktarma
//    CaptureCandidates'a yazmaz. Tek koruma DriftImportDedupSource:
//    (ownerRef, deletedAt IS NULL, gün, |tutar|±0.005). Not/kategori/tür
//    anahtara GİRMEZ.
//  * Plan, apply'dan ÖNCE tüm satırlar için hesaplanır; dosya-içi özdeş
//    satırlar birbirini mükerrer yapmaz.
//  * Mood hiç mükerrer sayılmaz (gün başına upsert); rutin: (rutin, gün);
//    varlık kaydı: (varlık, gün, tutar|null).
//  * Mükerrer satır varsayılan ATLANIR (önizlemede görünür); kullanıcı
//    includeDuplicates ile bilerek yazdırabilir.
import 'package:drift/drift.dart' show Constant, OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/import_parsers.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';

class _CrashAt implements Exception {
  const _CrashAt(this.call);
  final int call;
  @override
  String toString() => 'simulated crash at addFinance call $call';
}

/// Gerçek tablolara yazan sink (finans/mood taklit — dosya başlığına bak).
class _DbSinks implements ImportSinks {
  _DbSinks(this.db, {this.failAtCall});
  final AppDatabase db;
  final int? failAtCall;
  int financeCalls = 0;
  final Map<String, ({int mood, String? note})> moods = {};
  static const _uuid = Uuid();

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? category,
    String? note,
    DateTime date,
  ) async {
    financeCalls++;
    if (failAtCall != null && financeCalls == failAtCall) {
      throw _CrashAt(financeCalls);
    }
    final now = DateTime.now().toUtc();
    await db
        .into(db.financeTransactions)
        .insert(
          FinanceTransactionsCompanion.insert(
            id: _uuid.v4(),
            ownerRef: const Value('guest'),
            date: _iso(date),
            type: type,
            amount: amount,
            category: category ?? 'general',
            note: Value(note ?? ''),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  @override
  Future<void> financeCell(double amount, DateTime date) async {}

  @override
  Future<void> setMood(int mood, DateTime date, {String? note}) async {
    final key = _iso(date);
    moods[key] = (mood: mood, note: note ?? moods[key]?.note);
  }

  @override
  Future<void> addAssetRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  }) async {
    await AssetsRepository(db).insertRecord(
      assetId: assetId,
      type: type,
      amount: amount,
      date: date,
      odometerKm: odometerKm,
      note: note,
    );
  }

  @override
  Future<void> markRoutineDay(
    String routineId,
    DateTime day, {
    required bool done,
    String? note,
  }) {
    final repo = RoutineRepository(db);
    return done
        ? repo.markCompleted(routineId, day, note: note)
        : repo.markSkipped(routineId, day, note: note);
  }
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  late AppDatabase db;
  late DriftImportDedupSource dedup;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dedup = DriftImportDedupSource(db);
  });
  tearDown(() async => db.close());

  const mapping = GenericFinanceMapping(
    dateCol: 0,
    amountCol: 1,
    categoryCol: 2,
    noteCol: 3,
    hasHeader: true,
  );
  const header = 'tarih,tutar,kategori,not\n';

  Future<List<FinanceTransactionData>> finRows({bool includeDeleted = false}) =>
      (db.select(db.financeTransactions)
            ..where(
              (t) =>
                  includeDeleted ? const Constant(true) : t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .get();

  /// parse → plan → apply (ImportScreen akışı). [sinks] verilmezse yeni sink.
  Future<ImportApplyResult> run(
    ImportParseReport report, {
    _DbSinks? sinks,
    bool includeDuplicates = false,
    String? targetAssetId,
    Map<String, String> routineIdByHabit = const {},
  }) async {
    final service = ImportApplyService(sinks ?? _DbSinks(db), dedup);
    final plan = await service.planImport(
      report.rows,
      targetAssetId: targetAssetId,
      routineIdByHabit: routineIdByHabit,
    );
    return service.apply(plan, includeDuplicates: includeDuplicates);
  }

  Future<ImportApplyResult> importCsv(
    String csv, {
    bool includeDuplicates = false,
    GenericFinanceMapping m = mapping,
  }) => run(parseGenericFinance(csv, m), includeDuplicates: includeDuplicates);

  Future<int> finCount() async => (await finRows()).length;

  test(
    'D01 aynı CSV dosyası ikinci kez: ikinci içe aktarma 0 yazar, tümü mükerrer',
    () async {
      const csv =
          '${header}2026-03-01,100.00,market,Migros\n2026-03-02,45.50,ulaşım,Metro\n2026-03-03,12.00,kafe,Kahve\n';
      final first = await importCsv(csv);
      expect(first.written, 3);
      expect(await finCount(), 3);

      final second = await importCsv(csv);
      expect(second.written, 0);
      expect(second.skippedDuplicates, 3);
      expect(await finCount(), 3);
    },
  );

  test(
    'D02 aynı dosya satırları yeniden sıralanmış: sıra önemsiz, çift kayıt yok',
    () async {
      const a =
          '${header}2026-03-01,100.00,market,Migros\n2026-03-02,45.50,ulaşım,Metro\n2026-03-03,12.00,kafe,Kahve\n';
      const b =
          '${header}2026-03-03,12.00,kafe,Kahve\n2026-03-01,100.00,market,Migros\n2026-03-02,45.50,ulaşım,Metro\n';
      expect((await importCsv(a)).written, 3);
      final second = await importCsv(b);
      expect(second.written, 0);
      expect(second.skippedDuplicates, 3);
      expect(await finCount(), 3);
    },
  );

  test(
    'D03 örtüşen tarih aralıklı iki dışa aktarma: yalnız yeni günler eklenir',
    () async {
      String export(int fromDay, int toDay) =>
          header +
          [
            for (var d = fromDay; d <= toDay; d++)
              '2026-04-${d.toString().padLeft(2, '0')},${100 + d}.00,market,gün $d',
          ].join('\n');
      final first = await importCsv(export(1, 10));
      expect(first.written, 10);
      expect(await finCount(), 10);

      final second = await importCsv(export(6, 15));
      expect(second.skippedDuplicates, 5); // gün 6-10
      expect(second.written, 5); // gün 11-15
      final rows = await finRows();
      expect(rows.length, 15);
      expect(rows.map((r) => r.date).toSet().length, 15);
    },
  );

  test(
    'D04 aynı tarih+tutar FARKLI not: varsayılan MÜKERRER işaretlenip atlanır (not anahtarda yok); '
    'kullanıcı "yine de ekle" derse yazılır — karar: sessiz değil, önizlemede görünür (ADR-0009)',
    () async {
      expect(
        (await importCsv('${header}2026-05-01,250.00,market,Migros\n')).written,
        1,
      );
      expect(await finCount(), 1);

      const other = '${header}2026-05-01,250.00,fatura,Elektrik\n';
      final skipped = await importCsv(other);
      expect(skipped.written, 0);
      expect(skipped.skippedDuplicates, 1);
      expect(await finCount(), 1);

      final forced = await importCsv(other, includeDuplicates: true);
      expect(forced.written, 1);
      final rows = await finRows();
      expect(rows.length, 2);
      expect(rows.map((r) => r.note).toSet(), {'Migros', 'Elektrik'});
    },
  );

  test('D05 aynı tarih+not FARKLI tutar: ayrı işlem, ikisi de kalır', () async {
    expect(
      (await importCsv('${header}2026-05-02,100.00,market,Migros\n')).written,
      1,
    );
    final second = await importCsv(
      '${header}2026-05-02,100.10,market,Migros\n',
    );
    expect(second.written, 1);
    expect(second.skippedDuplicates, 0);
    final rows = await finRows();
    expect(rows.length, 2);
    expect(rows.map((r) => r.amount).toSet(), {100.0, 100.1});
  });

  test(
    'D06 aynı dosyada iki özdeş meşru satır (iki kahve): ikisi de yazılır; yeniden yüklemede ikisi de mükerrer',
    () async {
      const csv =
          '${header}2026-05-03,12.00,kafe,Kahve\n2026-05-03,12.00,kafe,Kahve\n';
      final first = await importCsv(csv);
      expect(first.written, 2); // plan apply'dan ÖNCE hesaplanır
      expect(first.skippedDuplicates, 0);
      expect(await finCount(), 2);

      final second = await importCsv(csv);
      expect(second.written, 0);
      expect(second.skippedDuplicates, 2);
      expect(await finCount(), 2);
    },
  );

  test(
    'D07 TR "1.234,50" ile "1234.50" aynı tutar: ikinci mükerrer; saklanan değer 1234.5',
    () async {
      expect(
        (await importCsv('${header}2026-05-04,"1.234,50",kira,A\n')).written,
        1,
      );
      final rows1 = await finRows();
      expect(rows1.single.amount, 1234.5);

      final second = await importCsv('${header}2026-05-04,1234.50,kira,A\n');
      expect(second.written, 0);
      expect(second.skippedDuplicates, 1);
      expect(await finCount(), 1);
    },
  );

  test(
    'D08 tutardaki boşluk + not kırpma; kategori/not harf farkı dedup\'ı ETKİLEMEZ (anahtar yalnız tarih+tutar): mükerrer',
    () async {
      expect(
        (await importCsv('${header}2026-05-05,30.00,Kafe,  Kahve  \n')).written,
        1,
      );
      expect((await finRows()).single.note, 'Kahve'); // kırpılmış

      final second = await importCsv(
        '${header}2026-05-05, 30.00 ,KAFE,KAHVE\n',
      );
      expect(second.written, 0);
      expect(second.skippedDuplicates, 1);
      expect(await finCount(), 1);

      // Harf farkı (Kafe/KAFE, Kahve/KAHVE) tek başına anahtarı değiştirmez;
      // tersine, tamamen farklı not da aynı gün+tutarda mükerrer sayılır (D04).
      final diffNote = await importCsv(
        '${header}2026-05-05,30.00,başka,Tamamen farklı not\n',
      );
      expect(diffNote.skippedDuplicates, 1);
      expect(await finCount(), 1);
    },
  );

  test(
    'D09 farklı tarih biçimi (gg.aa.yyyy / yyyy-aa-gg / gg/aa/yyyy) aynı gün: tek kayıt',
    () async {
      expect(
        (await importCsv('${header}05.03.2026,75.00,market,X\n')).written,
        1,
      );
      final iso = await importCsv('${header}2026-03-05,75.00,market,X\n');
      expect(iso.skippedDuplicates, 1);
      final slash = await importCsv('${header}5/3/2026,75.00,market,X\n');
      expect(slash.skippedDuplicates, 1);
      final rows = await finRows();
      expect(rows.length, 1);
      expect(rows.single.date, '2026-03-05');
    },
  );

  test(
    'D10 farklı kaynak (Fuelio vs genel CSV) aynı işlem: AYRI defterler — varlık kaydı ile finans '
    'birbirini mükerrer saymaz (ADR: import finansa köprülenmez); her biri kendi içinde tekilleşir',
    () async {
      final assetId = await AssetsRepository(
        db,
      ).upsertAsset(name: 'Araba', kind: 'vehicle');
      const fuelio =
          '"## Vehicle"\n'
          '"Name","Description","DistUnit","FuelUnit","ConsumptionUnit","ImportCSVDateFormat","VIN","Insurance","Plate","Make","Model","Year","TankCount","Tank1Type","Tank2Type"\n'
          '"Car","Description","1","1","1","yyyy-MM-dd","","","","","",,"1","100","0"\n'
          '"## Log"\n'
          '"Data","Odo (mi)","Fuel (us gallons)","Full","Price (optional)","mpg (optional)","latitude (optional)","longitude (optional)","City (optional)","Notes (optional)","Missed","TankNumber","FuelType","VolumePrice","StationID (optional)"\n'
          '"2026-06-01","1000","10","1","800.0",,,,,"","0","1","0","2.0",\n';
      final fuelFirst = await run(parseFuelio(fuelio), targetAssetId: assetId);
      expect(fuelFirst.written, 1);
      final generic = await importCsv(
        '${header}2026-06-01,800.00,akaryakıt,Shell\n',
      );
      expect(generic.written, 1); // finans defteri ayrı
      expect(generic.skippedDuplicates, 0);

      final fuelSecond = await run(parseFuelio(fuelio), targetAssetId: assetId);
      expect(fuelSecond.written, 0);
      expect(fuelSecond.skippedDuplicates, 1);
      final genericSecond = await importCsv(
        '${header}2026-06-01,800.00,akaryakıt,Shell\n',
      );
      expect(genericSecond.skippedDuplicates, 1);

      expect(await finCount(), 1);
      final assetRows = await db.select(db.assetMaintenanceRecords).get();
      expect(assetRows.length, 1);
      expect(assetRows.single.amount, 800.0);
    },
  );

  test(
    'D11 manuel girilmiş aynı işlem sonra içe aktarılır: mükerrer sayılır, manuel kayıt korunur',
    () async {
      final now = DateTime.now().toUtc();
      await db
          .into(db.financeTransactions)
          .insert(
            FinanceTransactionsCompanion.insert(
              id: 'manual-1',
              ownerRef: const Value('guest'),
              date: '2026-06-02',
              type: 'expense',
              amount: 64.9,
              category: 'market',
              note: const Value('elle girdim'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      expect(await finCount(), 1);

      final res = await importCsv(
        '${header}2026-06-02,64.90,market,Banka ekstresi\n',
      );
      expect(res.written, 0);
      expect(res.skippedDuplicates, 1);
      final rows = await finRows();
      expect(rows.length, 1);
      expect(rows.single.id, 'manual-1');
      expect(rows.single.note, 'elle girdim');
    },
  );

  test(
    'D12 yarıda kalan içe aktarma yeniden denenir: eksikler tamamlanır, yazılanlar çiftlenmez',
    () async {
      final csv =
          header +
          [
            for (var d = 1; d <= 5; d++)
              '2026-07-0$d,${10 * d}.00,genel,satır $d',
          ].join('\n');
      final report = parseGenericFinance(csv, mapping);

      // 1. deneme: 3. addFinance çağrısında çöker → 2 satır yazılmış olur.
      final service1 = ImportApplyService(_DbSinks(db, failAtCall: 3), dedup);
      final plan1 = await service1.planImport(report.rows);
      await expectLater(service1.apply(plan1), throwsA(isA<_CrashAt>()));
      expect(await finCount(), 2);

      // Ekran catch'te planı yeniden hesaplar (mühür P1-1) → yalnız kuyruk apply.
      final service2 = ImportApplyService(_DbSinks(db), dedup);
      final plan2 = await service2.planImport(report.rows);
      expect(plan2.items.map((i) => i.decision).toList(), [
        ImportRowDecision.duplicate,
        ImportRowDecision.duplicate,
        ImportRowDecision.apply,
        ImportRowDecision.apply,
        ImportRowDecision.apply,
      ]);
      final retry = await service2.apply(plan2);
      expect(retry.written, 3);
      expect(retry.skippedDuplicates, 2);
      final rows = await finRows();
      expect(rows.length, 5);
      expect(rows.map((r) => r.amount).toList(), [
        10.0,
        20.0,
        30.0,
        40.0,
        50.0,
      ]);

      // Sayaçlı dedup: çökme iki ÖZDEŞ satırın ARASINDA olsa da yeniden
      // denemede yalnız eksik (N-M=1) satır yazılır.
      final twin = parseGenericFinance(
        '${header}2026-07-20,12.00,kafe,Kahve\n2026-07-20,12.00,kafe,Kahve\n',
        mapping,
      );
      final crashing = ImportApplyService(_DbSinks(db, failAtCall: 2), dedup);
      await expectLater(
        crashing.apply(await crashing.planImport(twin.rows)),
        throwsA(isA<_CrashAt>()),
      );
      expect(await finCount(), 6); // 5 + ilk kahve
      final healthy = ImportApplyService(_DbSinks(db), dedup);
      final retryTwin = await healthy.apply(
        await healthy.planImport(twin.rows),
      );
      expect(retryTwin.written, 1);
      expect(retryTwin.skippedDuplicates, 1);
      expect(await finCount(), 7);
    },
  );

  test(
    'D13 soft-silinmiş (deletedAt) işlemle aynı satırın yeniden içe aktarımı: silinmiş SAYILMAZ, '
    'satır yeniden yazılır (silinmiş kayıt yerinde kalır) — karar: kullanıcı silmişse yeniden içe '
    'aktarma onu geri getirir; ADR-0009',
    () async {
      expect(
        (await importCsv('${header}2026-07-10,500.00,kira,Temmuz\n')).written,
        1,
      );
      final id = (await finRows()).single.id;
      await (db.update(
        db.financeTransactions,
      )..where((t) => t.id.equals(id))).write(
        FinanceTransactionsCompanion(deletedAt: Value(DateTime.now().toUtc())),
      );
      expect(await finCount(), 0); // aktif satır yok
      expect((await finRows(includeDeleted: true)).length, 1);

      final res = await importCsv('${header}2026-07-10,500.00,kira,Temmuz\n');
      expect(res.written, 1);
      expect(res.skippedDuplicates, 0);
      expect(await finCount(), 1);
      expect((await finRows(includeDeleted: true)).length, 2);
    },
  );

  test(
    'D14 farklı sahip (ownerRef) izolasyonu: başka hesabın/sahipsiz arşivin satırı mükerrer sayılmaz',
    () async {
      final now = DateTime.now().toUtc();
      for (final owner in ['acct:baska', '']) {
        await db
            .into(db.financeTransactions)
            .insert(
              FinanceTransactionsCompanion.insert(
                id: 'o-$owner',
                ownerRef: Value(owner),
                date: '2026-07-11',
                type: 'expense',
                amount: 99.0,
                category: 'genel',
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
      expect((await db.select(db.financeTransactions).get()).length, 2);

      final res = await importCsv('${header}2026-07-11,99.00,genel,X\n');
      expect(res.written, 1);
      expect(res.skippedDuplicates, 0);
      final all = await db.select(db.financeTransactions).get();
      expect(all.length, 3);
      expect(all.where((r) => r.ownerRef == 'guest').length, 1);

      // Şimdi guest kendi satırını mükerrer görür; diğerleri hâlâ dokunulmaz.
      final again = await importCsv('${header}2026-07-11,99.00,genel,X\n');
      expect(again.skippedDuplicates, 1);
      expect((await db.select(db.financeTransactions).get()).length, 3);
    },
  );

  test('D15 boş / yalnız başlıklı dosya: 0 satır, 0 yazım, hata yok', () async {
    for (final csv in ['', '\n', header, '$header\n\n']) {
      final report = parseGenericFinance(csv, mapping);
      expect(report.rows, isEmpty, reason: 'girdi: "$csv"');
      final res = await run(report);
      expect(res.written, 0);
      expect(res.skippedDuplicates, 0);
    }
    expect(await finCount(), 0);
  });

  test(
    'D16 sıfır tutarlı satır: parser kabul eder ve yazılır (FinanceEntryService sonlu sıfıra izin verir); '
    'yeniden yüklemede mükerrer — karar: sıfır satır korunur ama çiftlenmez',
    () async {
      const csv = '${header}2026-07-12,0,genel,Ücretsiz\n';
      final first = await importCsv(csv);
      expect(first.written, 1);
      expect((await finRows()).single.amount, 0.0);
      final second = await importCsv(csv);
      expect(second.written, 0);
      expect(second.skippedDuplicates, 1);
      expect(await finCount(), 1);
    },
  );

  test(
    'D17 negatif tutar: işaret mutlak değere çevrilir (gider); "-50" ile "50" aynı işlem sayılır. '
    'Gelir ve gider aynı gün+tutarda birbirini mükerrer SAYMAZ (tür anahtarda)',
    () async {
      expect(
        (await importCsv('${header}2026-07-13,-50.00,market,İade?\n')).written,
        1,
      );
      final rows = await finRows();
      expect(rows.single.amount, 50.0);
      expect(rows.single.type, 'expense');

      final plus = await importCsv('${header}2026-07-13,50.00,market,İade?\n');
      expect(plus.skippedDuplicates, 1);
      expect(await finCount(), 1);

      // Tür sütunlu eşleme: gelir 50 aynı gün giderle ÇAKIŞMAZ → yazılır.
      const typed = GenericFinanceMapping(
        dateCol: 0,
        amountCol: 1,
        typeCol: 2,
        hasHeader: true,
      );
      const incomeCsv = 'tarih,tutar,tür\n2026-07-13,50.00,gelir\n';
      final income = await importCsv(incomeCsv, m: typed);
      expect(income.written, 1);
      expect(income.skippedDuplicates, 0);
      expect((await finRows()).map((r) => r.type).toSet(), {
        'expense',
        'income',
      });

      // Aynı gelir dosyası ikinci kez: aynı tür → mükerrer (idempotens).
      final again = await importCsv(incomeCsv, m: typed);
      expect(again.written, 0);
      expect(again.skippedDuplicates, 1);
      expect(await finCount(), 2);
    },
  );

  test(
    'D12 sayaçlı dedup: yarıda kalan importta 2 özdeş satırdan biri yazılmışsa yeniden denemede yalnız eksik olan yazılır',
    () async {
      const csv =
          '${header}2026-07-14,12.00,kafe,Kahve\n2026-07-14,12.00,kafe,Kahve\n';
      final report = parseGenericFinance(csv, mapping);
      final service1 = ImportApplyService(_DbSinks(db, failAtCall: 2), dedup);
      final plan1 = await service1.planImport(report.rows);
      await expectLater(service1.apply(plan1), throwsA(isA<_CrashAt>()));
      expect(await finCount(), 1);

      final service2 = ImportApplyService(_DbSinks(db), dedup);
      final plan2 = await service2.planImport(report.rows);
      expect(plan2.items.map((i) => i.decision).toList(), [
        ImportRowDecision.duplicate,
        ImportRowDecision.apply,
      ]);
      final retry = await service2.apply(plan2);
      expect(retry.written, 1);
      expect(await finCount(), 2);

      // Tam yazıldıktan sonra üçüncü deneme: 0 yeni.
      final third = await importCsv(csv);
      expect(third.written, 0);
      expect(third.skippedDuplicates, 2);
    },
  );

  test(
    'D18 büyük dosya (2100 satır) tekrar yüklenince çiftlenme sıfır',
    () async {
      const n = 2100;
      final buf = StringBuffer(header);
      for (var i = 0; i < n; i++) {
        final day = DateTime(2024, 1, i % 365 + 1);
        buf.writeln(
          '${_iso(day)},${(10 + i).toStringAsFixed(2)},genel,satır $i',
        );
      }
      final csv = buf.toString();
      final first = await importCsv(csv);
      expect(first.written, n);
      expect(await finCount(), n);

      final second = await importCsv(csv);
      expect(second.written, 0);
      expect(second.skippedDuplicates, n);
      expect(await finCount(), n);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test(
    'D19 Daylio mood tekrar içe aktarımı: mood mükerrer SAYILMAZ (plan apply). Kalıcı sayım TEST ÇİFTİ; gerçek üretimde mood değeri/notu ezilir (ADR-0009 açık sınır g)',
    () async {
      const daylio =
          'full_date,date,weekday,time,mood,activities,note_title,note\n'
          '2026-08-01,1 Ağustos,Cumartesi,10:00,good,spor | okuma,Başlık,Gövde\n'
          '2026-08-02,2 Ağustos,Pazar,10:00,bad,,,\n'
          '2026-08-03,3 Ağustos,Pazartesi,10:00,rad,,,\n';
      final sinks = _DbSinks(db);
      final first = await run(parseDaylio(daylio), sinks: sinks);
      expect(first.written, 3);
      expect(sinks.moods.length, 3);
      expect(sinks.moods['2026-08-01']!.mood, 4);
      // Parser çıktısı (fake değil): not metni.
      expect(sinks.moods['2026-08-01']!.note, 'Başlık Gövde, [spor, okuma]');

      // Aynı dosya + bir günün etiketi düzeltilmiş: mood mükerrer SAYILMAZ
      // (idempotent upsert) → 3 yazım, yine 3 gün, değer güncellenir.
      final edited = daylio.replaceFirst(
        '2,2 Ağustos,Pazar,10:00,bad',
        '2,2 Ağustos,Pazar,10:00,good',
      );
      final second = await run(parseDaylio(edited), sinks: sinks);
      expect(second.written, 3);
      expect(second.skippedDuplicates, 0);
      expect(sinks.moods.length, 3);
      // Yalnız fake haritanın davranışı: gerçek submitMoodOnly için ADR-0009 (a).
      expect(sinks.moods['2026-08-02']!.mood, 4);
    },
  );

  test(
    'D20 Loop rutin tekrar içe aktarımı: (rutin,gün) mükerrer atlanır, log sayısı değişmez; yapıldı/atlandı karışık',
    () async {
      final repo = RoutineRepository(db);
      final readId = await repo.createCustom(
        name: 'Okuma',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final runId = await repo.createCustom(
        name: 'Koşu',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      const loop =
          'Date,Okuma,Koşu\n'
          '2026-08-03,YES_MANUAL,SKIP\n'
          '2026-08-02,YES_AUTO,NO\n'
          '2026-08-01,NO,YES_MANUAL\n';
      final ids = {'Okuma': readId, 'Koşu': runId};
      final first = await run(
        parseLoop({'Checkmarks.csv': loop}),
        routineIdByHabit: ids,
      );
      expect(first.written, 4); // NO hücreleri üretilmez
      var logs = await db.select(db.routineLogs).get();
      expect(logs.length, 4);
      expect(logs.where((l) => l.skipped).length, 1);

      final second = await run(
        parseLoop({'Checkmarks.csv': loop}),
        routineIdByHabit: ids,
      );
      expect(second.written, 0);
      expect(second.skippedDuplicates, 4);
      logs = await db.select(db.routineLogs).get();
      expect(logs.length, 4);
    },
  );

  group('LIFE-P1-01c satır bazlı "yine de ekle"', () {
    const seed =
        '${header}2026-04-01,10.00,a,A\n2026-04-02,20.00,b,B\n2026-04-03,30.00,c,C\n';
    // 0..2 mükerrer olacak; 3 yeni.
    const again = '${seed}2026-04-04,40.00,d,N\n';

    Future<(ImportApplyService, ImportPlan)> planAgain() async {
      expect((await importCsv(seed)).written, 3);
      final service = ImportApplyService(_DbSinks(db), dedup);
      final plan = await service.planImport(
        parseGenericFinance(again, mapping).rows,
      );
      expect(plan.items.map((i) => i.decision).toList(), [
        ImportRowDecision.duplicate,
        ImportRowDecision.duplicate,
        ImportRowDecision.duplicate,
        ImportRowDecision.apply,
      ]);
      return (service, plan);
    }

    test(
      'karışık plan: seçili mükerrerler + yeni yazılır, seçilmeyen atlanır',
      () async {
        final (service, plan) = await planAgain();
        final r = await service.apply(plan, includeDuplicateIndexes: {0, 2});
        expect(r.written, 3); // A, C (mükerrer, seçili) + N (yeni)
        expect(r.skippedDuplicates, 1); // B
        final amounts = (await finRows()).map((x) => x.amount).toList();
        expect(amounts.where((a) => a == 10.0).length, 2);
        expect(amounts.where((a) => a == 20.0).length, 1);
        expect(amounts.where((a) => a == 30.0).length, 2);
        expect(amounts.where((a) => a == 40.0).length, 1);
        expect(await finCount(), 6);
      },
    );

    test(
      'varsayılan: hiç mükerrer eklenmez, yalnız yeni satır yazılır',
      () async {
        final (service, plan) = await planAgain();
        final r = await service.apply(plan);
        expect(r.written, 1);
        expect(r.skippedDuplicates, 3);
        expect(await finCount(), 4);
      },
    );

    test(
      'yeni satırın indeksi seçime girse de çift yazılmaz; boş seçim = atla',
      () async {
        final (service, plan) = await planAgain();
        final r = await service.apply(plan, includeDuplicateIndexes: {3, 99});
        expect(r.written, 1);
        expect(r.skippedDuplicates, 3);
        expect(await finCount(), 4);
      },
    );

    test(
      'includeDuplicates:true (tümünü seç kısayolu) hepsini yazar',
      () async {
        final (service, plan) = await planAgain();
        final r = await service.apply(plan, includeDuplicates: true);
        expect(r.written, 4);
        expect(r.skippedDuplicates, 0);
        expect(await finCount(), 7);
      },
    );
  });
}
