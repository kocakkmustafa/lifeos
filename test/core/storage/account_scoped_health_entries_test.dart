// LIFE-246: sağlık günlüğü (`health_daily_entries`) HESABA bağlıdır
// (`<scope>::<dateKey>`); kapsamsız eski kayıt ilk giren hesaba bir kez taşınır.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:health/health.dart' as sdk;
import 'package:lifeos/features/health/integrations/health_platform_service_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

String _today() => DateTime.now().toIso8601String().split('T')[0];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);

  Map<String, dynamic> entry(String tag) => {
    'dateKey': _today(),
    'sleepHours': 7.5,
    'tag': tag,
  };

  Future<void> boot() =>
      HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(key));

  Box<Map> box() => Hive.box<Map>('health_daily_entries');

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_246_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    HealthEntryStore.debugReset();
    await boot();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('(1) A hesabının sağlık kaydı B hesabında okunmaz; A\'ya dönünce '
      'durur', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(_today(), entry('a'));
    expect(HiveService.readHealthEntry(_today())!['tag'], 'a');
    expect(HiveService.readRecentHealthEntries(7), hasLength(1));

    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readHealthEntry(_today()), isNull);
    // Doktor raporu, analiz/seri ve ikiz bu yoldan okur.
    expect(HiveService.readRecentHealthEntries(7), isEmpty);
    await HiveService.writeHealthEntry(_today(), entry('b'));
    expect(HiveService.readHealthEntry(_today())!['tag'], 'b');

    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readHealthEntry(_today())!['tag'], 'a');
    final recent = HiveService.readRecentHealthEntries(7);
    expect(recent.map((e) => e['tag']), ['a']);
  });

  test('(1b) DailyEntryRepository kayıtları da hesaba bağlı', () async {
    final repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    final day = DateTime.now();
    ScopeService.setCurrentUserId('hesap-a');
    final e = DailyEntry(
      id: 'e1',
      date: day,
      module: 'health',
      trackerType: 'water',
      value: 250,
      unit: 'ml',
      source: 'manual',
      createdAt: day,
    );
    await repo.addEntry(e);
    expect(repo.listEntriesByDate(day), hasLength(1));
    ScopeService.setCurrentUserId('hesap-b');
    expect(repo.listEntriesByDate(day), isEmpty);
    expect(repo.sumByDateAndType(day, 'water'), 0);
    await expectLater(repo.deleteEntry('e1'), completes);
    ScopeService.setCurrentUserId('hesap-a');
    expect(repo.listEntriesByDate(day), hasLength(1)); // B silemedi
  });

  test('(1d) ekrandaki sağlık listesi hesap değişiminde yenilenir; A\'nın '
      'önbelleği B\'de kalmaz', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final repo = container.read(dailyEntryRepositoryProvider);
    await repo.ensureBoxOpen();
    final day = DateTime(2026, 7, 19);
    ScopeService.setCurrentUserId('hesap-a');
    await repo.addEntry(
      DailyEntry(
        id: 'a1',
        date: day,
        module: 'health',
        trackerType: 'water',
        value: 500,
        unit: 'ml',
        source: 'manual',
        createdAt: day,
      ),
    );
    final now = DateTime.now();
    await repo.addEntry(
      DailyEntry(
        id: 'a-uyku',
        date: now,
        module: 'health',
        trackerType: TrackerTypes.sleepTstMin,
        value: 420,
        unit: 'min',
        source: 'manual',
        createdAt: now,
      ),
    );
    final sub = container.listen(healthEntriesProvider(day), (_, _) {});
    addTearDown(sub.close);
    final sleep = container.listen(sleepEntriesProvider, (_, _) {});
    addTearDown(sleep.close);
    expect(sub.read(), hasLength(1));
    expect(sleep.read(), hasLength(1));
    // Hesap değişimi: app.dart kapsamı değiştirir ve appRefreshProvider'ı
    // artırır.
    ScopeService.setCurrentUserId('hesap-b');
    container.read(appRefreshProvider.notifier).bump();
    expect(container.read(healthEntriesProvider(day)), isEmpty);
    expect(container.read(sleepEntriesProvider), isEmpty);
  });

  test('(2e) silmede korunan işaret anahtarları HealthEntryStore ile aynı', () {
    expect(
      HealthEntryStore.metaFlagKeys,
      {'healthEntriesScopeAdopted', 'healthEntriesAdoptedBy'},
      reason:
          'hive_service `_appMetaKeysSurvivingWipe` bu iki dizgiyi açık '
          'yazar; anahtar değişirse orada da değişmeli',
    );
  });

  test(
    '(1c) kutu açılışı beklenirken hesap değişirse kayıt/güncelleme/'
    'silme başlatan hesaba gider, yeni hesabın anahtarına dokunmaz',
    () async {
      final repo = DailyEntryRepository();
      await repo.ensureBoxOpen();
      final day = DateTime.now();
      DailyEntry mk(String id) => DailyEntry(
        id: id,
        date: day,
        module: 'health',
        trackerType: 'water',
        value: 250,
        unit: 'ml',
        source: 'manual',
        createdAt: day,
      );
      // Kapsam değişimi süren işlemi SONUNDA iptal sayar (BackupLifecycle);
      // yazma o ana dek yapılmış olur: başlatan hesabın anahtarına gitmeli.
      final cancelled = throwsA(isA<BackupOperationCancelled>());
      ScopeService.setCurrentUserId('hesap-a');
      final add = repo.addEntry(mk('e1'));
      ScopeService.setCurrentUserId('hesap-b');
      await expectLater(add, cancelled);
      expect(box().containsKey('hesap-b::e1'), isFalse);
      expect(box().containsKey('hesap-a::e1'), isTrue);
      // B'de aynı kimlikli kendi kaydı var; A'nın yarıda kalan güncellemesi ve
      // silmesi ona dokunmaz.
      await repo.addEntry(mk('e1'));
      ScopeService.setCurrentUserId('hesap-a');
      final upd = repo.updateEntry('e1', value: 999);
      ScopeService.setCurrentUserId('hesap-b');
      await expectLater(upd, cancelled);
      expect(box().get('hesap-a::e1')!['value'], 999);
      expect(box().get('hesap-b::e1')!['value'], 250);
      ScopeService.setCurrentUserId('hesap-a');
      final del = repo.deleteEntry('e1');
      ScopeService.setCurrentUserId('hesap-b');
      await expectLater(del, cancelled);
      expect(box().containsKey('hesap-a::e1'), isFalse);
      expect(box().containsKey('hesap-b::e1'), isTrue);
    },
  );

  test('(2) kapsamsız eski kayıt ilk giren hesaba taşınır, silinmez; '
      'hedefte aynı tarih varsa hedef ezilmez', () async {
    await box().put('2026-01-01', entry('eski-1'));
    await box().put(_today(), entry('eski-bugun'));
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(_today(), entry('a-kendi'));
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();

    expect(box().get('hesap-a::2026-01-01')!['tag'], 'eski-1');
    expect(box().containsKey('2026-01-01'), isFalse); // taşındı, kopya yok
    // Çakışan tarih: hesabın kendi kaydı korunur, eski kayıt kaybolmaz.
    expect(HiveService.readHealthEntry(_today())!['tag'], 'a-kendi');
    expect(box().get(_today())!['tag'], 'eski-bugun');

    // İkinci hesap sonraki açılışta sahiplenemez, eski kayıtları göremez.
    await boot();
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readHealthEntry('2026-01-01'), isNull);
    expect(box().get(_today())!['tag'], 'eski-bugun');
    // B hiçbir kayıt sahiplenmedi: kutuda `hesap-b::` anahtarı yok.
    expect(
      box().keys.where((k) => k.toString().startsWith('hesap-b::')),
      isEmpty,
    );
  });

  test('(2b) LIFE-247: misafirin sağlık kayıtları (eski ve misafirken '
      'yazılan) o cihazda ilk ELLE giriş yapan hesaba geçer; ikinci hesap '
      'almaz', () async {
    await box().put('2026-01-01', entry('eski-1'));
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    expect(box().containsKey('guest::2026-01-01'), isTrue);
    await HiveService.writeHealthEntry('2026-01-02', entry('misafir'));
    ScopeService.setCurrentUserId('hesap-a'); // geri yükleme yok
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readHealthEntry('2026-01-01')!['tag'], 'eski-1');
    expect(HiveService.readHealthEntry('2026-01-02')!['tag'], 'misafir');
    expect(
      box().keys.where((k) => k.toString().startsWith('guest::')),
      isEmpty,
    );
    // A çıktı, misafir yeni kayıt yazdı, B girdi: B almaz, kayıt silinmez.
    ScopeService.setCurrentUserId(null);
    await HiveService.writeHealthEntry('2026-01-03', entry('misafir-2'));
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readHealthEntry('2026-01-03'), isNull);
    expect(box().get('guest::2026-01-03')!['tag'], 'misafir-2');
  });

  test('(2b2) LIFE-247: hesabın kendi sağlık kaydı varsa misafir kayıtları '
      'taşınmaz, misafirde kalır', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry('2026-02-01', entry('a-kendi'));
    ScopeService.setCurrentUserId(null);
    await HiveService.writeHealthEntry('2026-02-01', entry('misafir'));
    await HiveService.writeHealthEntry('2026-02-02', entry('misafir-2'));
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readHealthEntry('2026-02-01')!['tag'], 'a-kendi');
    expect(HiveService.readHealthEntry('2026-02-02'), isNull);
    expect(box().get('guest::2026-02-01')!['tag'], 'misafir');
    expect(box().get('guest::2026-02-02')!['tag'], 'misafir-2');
  });

  test('(2c) Hive hazır değilken çağrı işaret koymaz, sonra çalışır', () async {
    await box().put('2026-01-01', entry('eski-1'));
    ScopeService.setCurrentUserId('hesap-a');
    HiveService.debugResetInitializedForTesting();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readAppMeta()?[HealthEntryStore.flagKey], isNull);
    expect(box().containsKey('2026-01-01'), isTrue);
    await boot();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readAppMeta()?[HealthEntryStore.flagKey], isTrue);
    expect(HiveService.readHealthEntry('2026-01-01')!['tag'], 'eski-1');
  });

  test('(2d) gizlilik silmesi sağlık sahiplenme işaretlerini app_meta\'da '
      'korur', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readAppMeta()?[HealthEntryStore.flagKey], isTrue);
    await HiveService.clearAllUserData();
    final meta = HiveService.readAppMeta();
    expect(meta?[HealthEntryStore.flagKey], isTrue);
    expect(meta?[HealthEntryStore.adoptedByKey], 'hesap-a');
    // LIFE-247: cihazın ilk hesabı kaydı da kuruluma ait, korunur.
    expect(
      (meta?[GuestDataClaim.metaKey] as Map?)?[GuestDataClaim.ownerField],
      'hesap-a',
    );
  });

  test('(3) hesap silinince yalnız o hesabın sağlık kayıtları gider', () async {
    await box().put('2026-02-02', entry('sahipsiz')); // kapsamsız eski kayıt
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(_today(), entry('a'));
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.writeHealthEntry(_today(), entry('b'));
    await HiveService.clearScopeData('hesap-a');
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readHealthEntry(_today()), isNull);
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readHealthEntry(_today())!['tag'], 'b');
    // Sahipsiz kapsamsız kayıt da, B'nin kaydı da kutuda durur.
    expect(box().get('2026-02-02')!['tag'], 'sahipsiz');
    expect(box().containsKey('hesap-b::${_today()}'), isTrue);
    expect(box().containsKey('hesap-a::${_today()}'), isFalse);
  });

  test('(4) tam dışa aktarım süzgeci bu kutuyu hesap kapsamlı sayar', () {
    expect(
      HiveService.allAccountScopedBoxNames,
      contains('health_daily_entries'),
    );
  });

  test('(4b) gerçek dışa aktarım dökümü: A\'nın sağlık kaydı B\'nin '
      'dökümünde yok, B\'ninki var', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(_today(), entry('a-benzersiz-kayit'));
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.writeHealthEntry(_today(), entry('b-benzersiz-kayit'));

    final svc = FullExportService(
      databases: const {},
      appVersion: '9.9.9',
      clock: () => DateTime.utc(2026, 12, 11),
    );
    final zip = {
      for (final f in ZipDecoder().decodeBytes(await svc.buildZip()).files)
        if (f.isFile) f.name: utf8.decode(f.content as List<int>),
    };
    final json = zip['boxes/health_daily_entries.json'];
    expect(json, isNotNull);
    expect(json, contains('b-benzersiz-kayit'));
    expect(json, isNot(contains('a-benzersiz-kayit')));
  });

  test('L2-021: silmesi yarım kalan kayıt dışa aktarıma girmez', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await box().put('hesap-a::h1', {'id': 'h1', 'tag': 'siliniyor-kayit'});
    await box().put('hesap-a::h2', {'id': 'h2', 'tag': 'duran-kayit'});
    await const CaptureEraseIntents().begin(
      'hesap-a',
      const CaptureEraseIntent(kind: 'water', day: '2026-11-08', entryId: 'h1'),
    );
    final svc = FullExportService(
      databases: const {},
      appVersion: '9.9.9',
      clock: () => DateTime.utc(2026, 12, 11),
    );
    final zip = {
      for (final f in ZipDecoder().decodeBytes(await svc.buildZip()).files)
        if (f.isFile) f.name: utf8.decode(f.content as List<int>),
    };
    final json = zip['boxes/health_daily_entries.json'];
    expect(json, contains('duran-kayit'));
    expect(json, isNot(contains('siliniyor-kayit')));
  });

  test(
    'LIFE-248 (a) dışa aktarım sürerken A→B: kapsam başta yakalanır, '
    'B\'nin verisi A\'nın dökümüne girmez ve dışa aktarım iptal olur',
    () async {
      ScopeService.setCurrentUserId('hesap-a');
      await HiveService.writeHealthEntry(_today(), entry('a-benzersiz-kayit'));
      ScopeService.setCurrentUserId('hesap-b');
      await HiveService.writeHealthEntry(_today(), entry('b-benzersiz-kayit'));
      ScopeService.setCurrentUserId('hesap-a');
      // Kutular kapalı: dışa aktarım açılış kapısında bekler.
      await Hive.close();
      final gate = Completer<void>();
      EncryptedBoxOpener.debugCipherProvider = () async {
        await gate.future;
        return HiveAesCipher(key);
      };
      final svc = FullExportService(
        databases: const {},
        appVersion: '9.9.9',
        clock: () => DateTime.utc(2026, 12, 11),
      );
      final pending = svc.buildZip();
      // Beklerken hesap değişir; sonra kapı açılır.
      ScopeService.setCurrentUserId('hesap-b');
      gate.complete();
      // Dosya verilmez: B'ye göre süzülmüş (A'nın adıyla sunulan) döküm yok.
      await expectLater(pending, throwsA(isA<BackupOperationCancelled>()));
    },
  );

  test('LIFE-248 (c) döküm süzgeci başta yakalanan kapsamı kullanır: kutu '
      'açılırken hesap B\'ye geçip A\'ya dönse de A\'nın verisi dökülür, '
      'B\'ninki dökülmez', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(_today(), entry('a-benzersiz-kayit'));
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.writeHealthEntry(_today(), entry('b-benzersiz-kayit'));
    ScopeService.setCurrentUserId('hesap-a');
    FullExportService newSvc() => FullExportService(
      databases: const {},
      appVersion: '9.9.9',
      clock: () => DateTime.utc(2026, 12, 11),
    );
    // Kuru koşu: kutu açılış sayısı.
    await Hive.close();
    var calls = 0;
    EncryptedBoxOpener.debugCipherProvider = () async {
      calls++;
      return HiveAesCipher(key);
    };
    await newSvc().buildZip();
    final total = calls;
    expect(total, greaterThan(1));
    // Asıl koşu: son açılışa dek hesap B; sonuncuda A'ya dönülür (bitiş
    // denetimi geçer), böylece kutular B etkinken dökülür.
    await Hive.close();
    calls = 0;
    EncryptedBoxOpener.debugCipherProvider = () async {
      calls++;
      ScopeService.setCurrentUserId(calls < total ? 'hesap-b' : 'hesap-a');
      return HiveAesCipher(key);
    };
    final zip = {
      for (final f in ZipDecoder().decodeBytes(await newSvc().buildZip()).files)
        if (f.isFile) f.name: utf8.decode(f.content as List<int>),
    };
    final json = zip['boxes/health_daily_entries.json'];
    expect(json, isNotNull);
    expect(json, contains('a-benzersiz-kayit'));
    expect(json, isNot(contains('b-benzersiz-kayit')));
  });

  test('LIFE-248 (b2) kapsamı yakalanmamış özet (accountScope null) hiçbir '
      'hesaba yazılmaz', () async {
    ScopeService.setCurrentUserId('hesap-b');
    final svc = HealthPlatformServiceImpl(health: _GatedHealth(Future.value()));
    final day = DateTime.now();
    await svc.syncToHive(
      DailyHealthSync(
        date: day,
        steps: 1,
        heartRates: const [],
        hrvReadings: const [],
        workouts: const [],
        activeCalories: 0,
        basalCalories: 0,
      ),
    );
    final dateKey = day.toIso8601String().split('T')[0];
    expect(box().containsKey('hesap-b::$dateKey'), isFalse);
    expect(box().containsKey('hesap-a::$dateKey'), isFalse);
  });

  test('LIFE-248 (b) sağlık özeti toplanırken A→B: kayıt başlatan A\'ya '
      'yazılır, B\'ye asla yazılmaz', () async {
    ScopeService.setCurrentUserId('hesap-a');
    final gate = Completer<void>();
    final fake = _GatedHealth(gate.future);
    final svc = HealthPlatformServiceImpl(health: fake);
    final day = DateTime.now();
    final collecting = svc.fetchAllDailyData(day);
    await Future<void>.delayed(Duration.zero);
    expect(fake.reads, isNotEmpty, reason: 'toplama kapıda beklemeli');
    ScopeService.setCurrentUserId('hesap-b');
    gate.complete();
    final data = await collecting;
    await svc.syncToHive(data);
    final dateKey = day.toIso8601String().split('T')[0];
    expect(box().containsKey('hesap-b::$dateKey'), isFalse);
    expect(box().containsKey('hesap-a::$dateKey'), isTrue);
  });

  test('L2-018 values collected before an erasure are not written after '
      'it', () async {
    ScopeService.setCurrentUserId('hesap-a');
    final gate = Completer<void>();
    final svc = HealthPlatformServiceImpl(health: _GatedHealth(gate.future));
    final collecting = svc.fetchAllDailyData(DateTime.now());
    await Future<void>.delayed(Duration.zero);
    await BackupLifecycle.wipe(() => HiveService.clearScopeData('hesap-a'));
    gate.complete();
    await svc.syncToHive(await collecting);
    expect(box().keys, isEmpty);
    expect(PersonalMetaBox.read(), isNot(contains('lastHealthSyncTime')));
  });

  test('L2-018 a sync writes its entry and its time', () async {
    ScopeService.setCurrentUserId('hesap-a');
    final svc = HealthPlatformServiceImpl(health: _GatedHealth(Future.value()));
    await svc.syncToHive(await svc.fetchAllDailyData(DateTime.now()));
    expect(box().keys, ['hesap-a::${_today()}']);
    expect(PersonalMetaBox.read(), contains('lastHealthSyncTime'));
  });
}

class _GatedHealth extends sdk.Health {
  _GatedHealth(this.gate);

  final Future<void> gate;
  final reads = <List<sdk.HealthDataType>>[];

  @override
  sdk.HealthPlatformType get platformType =>
      sdk.HealthPlatformType.googleHealthConnect;

  @override
  bool isDataTypeAvailable(sdk.HealthDataType type) =>
      sdk.dataTypeKeysAndroid.contains(type);

  @override
  Future<List<sdk.HealthDataPoint>> getHealthDataFromTypes({
    required List<sdk.HealthDataType> types,
    Map<sdk.HealthDataType, sdk.HealthDataUnit>? preferredUnits,
    required DateTime startTime,
    required DateTime endTime,
    int? limit,
    List<sdk.RecordingMethod> recordingMethodsToFilter = const [],
  }) async {
    reads.add(List.of(types));
    await gate;
    return [];
  }
}
