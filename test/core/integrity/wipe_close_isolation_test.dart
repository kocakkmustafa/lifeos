import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The platform interface comes with shared_preferences; only this test uses it.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// LIFE-229A · sıfırlamada kapatma hataları tek tek yalıtılır, dosya silme
// sürer, anahtar silindikten sonra başarısız silmede `reopenAll` denenmez.

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

class _Probe implements PrivateDataResource {
  _Probe({this.closeThrows = false});
  final bool closeThrows;
  int closes = 0;
  int reopens = 0;
  @override
  Future<void> closeForErasure() async {
    closes++;
    if (closeThrows) throw StateError('kapatma hatası (probe)');
  }

  @override
  Future<void> reopenAfterErasure() async => reopens++;
  @override
  void invalidatePrivateState() {}
}

class _ThrowingBrainDatabase extends BrainDatabase {
  _ThrowingBrainDatabase() : super(NativeDatabase.memory());
  @override
  Future<void> close() async => throw StateError('brain kapatma hatası');
}

/// Yanlış anahtar: açıcı başarılı (opened=true), ilk sorgu düşer, kapanış da düşer.
class _BrokenCipherExecutor extends Fake implements QueryExecutor {
  @override
  SqlDialect get dialect => SqlDialect.sqlite;
  @override
  Future<bool> ensureOpen(QueryExecutorUser user) async =>
      throw StateError('file is not a database');
  @override
  Future<void> close() async => throw StateError('delegate.close düştü');
}

/// Depo dolu: sıfırlama işaretinin yazımı diske inmez.
class _FullDiskStore extends InMemorySharedPreferencesStore {
  _FullDiskStore() : super.empty();
  final failing = <String>{};
  @override
  Future<bool> setValue(String valueType, String key, Object value) async =>
      failing.contains(value) ? false : super.setValue(valueType, key, value);
}

/// Yerel oturum silinemiyor: silme, HİÇBİR dosyaya dokunmadan durur.
class _StuckAuth extends Fake implements GoTrueClient {
  bool stuck = true;
  @override
  Session? get currentSession => stuck ? _FakeSession() : null;
  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.local}) async {}
}

class _FakeSession extends Fake implements Session {}

class _StuckClient extends Fake implements SupabaseClient {
  @override
  final _StuckAuth auth = _StuckAuth();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Map<String, String> values;
  late bool ignoreDelete;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_wipe_iso_');
    for (final name in ['support', 'documents', 'cache']) {
      await Directory('${fixture.path}/$name').create();
    }
    values = {'some.key': 'synthetic'};
    ignoreDelete = false;
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          final args = call.arguments as Map;
          final key = args['key'] as String?;
          switch (call.method) {
            case 'read':
              return values[key];
            case 'write':
              values[key!] = args['value'] as String;
              return null;
            case 'delete':
              values.remove(key);
              return null;
            case 'deleteAll':
              if (!ignoreDelete) values.clear();
              return null;
            case 'readAll':
              return Map.of(values);
            default:
              throw UnsupportedError('Unexpected fixture method');
          }
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    await fixture.delete(recursive: true);
  });

  File dbFile(String name) =>
      File('${fixture.path}/documents/$name')..writeAsBytesSync([1, 2, 3]);

  Future<void> wipe({SupabaseClient? authClient}) =>
      SecureWipeService.wipeAllData(
        authClient: authClient,
        documentsDir: Directory('${fixture.path}/documents'),
        supportDir: Directory('${fixture.path}/support'),
        tempDir: Directory('${fixture.path}/cache'),
      );

  test(
    'bir kaynağın kapatma hatası öbürünü ve dosya silmeyi durdurmaz',
    () async {
      final bad = _Probe(closeThrows: true);
      final good = _Probe();
      PrivateDataResources.register(bad);
      PrivateDataResources.register(good);
      addTearDown(() {
        PrivateDataResources.unregister(bad);
        PrivateDataResources.unregister(good);
      });
      final main = dbFile('lifeos_encrypted.sqlite');
      final brain = dbFile('brain.sqlite');

      await wipe();

      expect(bad.closes, 1);
      expect(
        good.closes,
        1,
        reason: 'hata öbür kaynağın kapanmasını engellemez',
      );
      expect(main.existsSync(), isFalse);
      expect(brain.existsSync(), isFalse);
      expect(await FailureJournal.getWipeState(), 'completed');
      expect(good.reopens, 1, reason: 'başarılı silmeden sonra yeniden açılır');
    },
  );

  test('YENİ-66a: güvenli silme süren hold\'u beklemeden kapsamı boşaltır, '
      'kuyruktaki eski geçiş düşer', () async {
    AccountSwitchBarrier.debugReset();
    addTearDown(() {
      AccountSwitchBarrier.debugReset();
      ScopeService.setCurrentUserId(null);
    });
    AccountSwitchBarrier.timeout = const Duration(minutes: 5);
    AccountSwitchBarrier.switchTo('a');
    final stuck = Completer<void>();
    final h = AccountSwitchBarrier.hold(() => stuck.future);
    final queued = AccountSwitchBarrier.switchTo('b');
    expect(queued, isA<Future<void>>());

    await wipe().timeout(const Duration(seconds: 20));

    expect(ScopeService.currentUserId(), equals(null));
    expect(AccountSwitchBarrier.timeoutCount, 0, reason: 'beklemedi');
    stuck.complete();
    await h;
    await queued;
    expect(
      ScopeService.currentUserId(),
      equals(null),
      reason: 'silmeden sonra eski hesaba dönülmez',
    );
  });

  test('anahtar silinip silme başarısız olursa reopenAll DENENMEZ', () async {
    final probe = _Probe();
    PrivateDataResources.register(probe);
    addTearDown(() => PrivateDataResources.unregister(probe));
    ignoreDelete = true;

    await expectLater(wipe(), throwsA(isA<StateError>()));

    expect(await FailureJournal.getWipeState(), 'started');
    expect(probe.closes, 1);
    expect(probe.reopens, 0, reason: 'anahtarsız yeniden açma yok');
  });

  // L2-013: açılış, yarım geri yüklemeye yarım sıfırlamadan ÖNCE bakar.
  test('yarım geri yükleme işareti, başlayan sıfırlamanın ilk işi olarak '
      'kalkar', () async {
    final marker = File(
      '${fixture.path}/support/${SetAsideFolders.restoreMarkerName}',
    )..writeAsStringSync('{}');
    final main = dbFile('lifeos_encrypted.sqlite');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const widgetChannel = MethodChannel('home_widget');
    (bool, bool, String?)? seen;
    messenger.setMockMethodCallHandler(widgetChannel, (call) async {
      seen ??= (
        marker.existsSync(),
        main.existsSync(),
        await FailureJournal.getWipeState(),
      );
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(widgetChannel, null));

    await wipe();

    expect(seen, (false, true, 'started'));
  });

  test('sürdürülen sıfırlama silmeye varmadan durursa da reopenAll '
      'DENENMEZ', () async {
    await FailureJournal.setWipeState('started');
    final probe = _Probe();
    PrivateDataResources.register(probe);
    addTearDown(() => PrivateDataResources.unregister(probe));

    await expectLater(
      wipe(authClient: _StuckClient()),
      throwsA(isA<StateError>()),
    );

    expect(probe.reopens, 0);
  });

  test('hiçbir şey silinmeden duran sıfırlama işaret bırakmaz', () async {
    final main = dbFile('lifeos_encrypted.sqlite');

    await expectLater(
      wipe(authClient: _StuckClient()),
      throwsA(isA<StateError>()),
    );

    expect(main.existsSync(), isTrue);
    expect(values, isNotEmpty);
    expect(await SecureWipeService.isResetPending(), isFalse);
    expect(await SecureWipeService.checkAndResumeWipe(), isFalse);
    expect(main.existsSync(), isTrue, reason: 'sonraki açılış silmez');
  });

  test(
    'silmesi başlamış sıfırlamanın işareti, sürdürme erken dursa da KALIR',
    () async {
      ignoreDelete = true;
      await expectLater(wipe(), throwsA(isA<StateError>()));
      expect(await SecureWipeService.isResetPending(), isTrue);

      await expectLater(
        wipe(authClient: _StuckClient()),
        throwsA(isA<StateError>()),
      );
      expect(await SecureWipeService.isResetPending(), isTrue);

      ignoreDelete = false;
      await wipe();
      expect(await SecureWipeService.isResetPending(), isFalse);
    },
  );

  group('işaret yazılamıyor (depo dolu)', () {
    late _FullDiskStore disk;
    setUp(() {
      SharedPreferences.resetStatic();
      SharedPreferencesStorePlatform.instance = disk = _FullDiskStore();
    });
    // Süreç ölür: bellekteki önbellek gider, diskteki kalır.
    Future<String?> stateAfterRestart() {
      SharedPreferences.resetStatic();
      return FailureJournal.getWipeState();
    }

    test(
      '«started» inmezse hiçbir şey silinmez ve yarım sıfırlama görünmez',
      () async {
        final main = dbFile('lifeos_encrypted.sqlite');
        disk.failing.add('started');

        await expectLater(wipe(), throwsA(isA<StateError>()));

        expect(main.existsSync(), isTrue);
        expect(values, isNotEmpty);
        expect(await SecureWipeService.isResetPending(), isFalse);
        expect(await stateAfterRestart(), isNot('started'));
      },
    );

    test('silmeden duran sıfırlama, hiçbir işaret yazılamasa da sonraki '
        'açılışta silmez', () async {
      final main = dbFile('lifeos_encrypted.sqlite');
      disk.failing.add('aborted');

      await expectLater(
        wipe(authClient: _StuckClient()),
        throwsA(isA<StateError>()),
      );

      expect(await stateAfterRestart(), isNot('started'));
      expect(await SecureWipeService.checkAndResumeWipe(), isFalse);
      expect(main.existsSync(), isTrue);
    });
  });

  test('closeAll: hepsi kapanır, ilk hata en sonda fırlar', () async {
    final bad = _Probe(closeThrows: true);
    final good = _Probe();
    PrivateDataResources.register(bad);
    PrivateDataResources.register(good);
    addTearDown(() {
      PrivateDataResources.unregister(bad);
      PrivateDataResources.unregister(good);
    });
    await expectLater(
      PrivateDataResources.closeAll(),
      throwsA(isA<StateError>()),
    );
    expect(good.closes, 1);
  });

  test(
    'PrivateDataErasure: brain kapatma düşse de appDatabase kapanır',
    () async {
      final appDb = AppDatabase.forTesting(NativeDatabase.memory());
      await appDb.customSelect('SELECT 1').get();
      final owner = BrainPersistenceOwner(
        _ThrowingBrainDatabase(),
        BrainStorageMode.inMemoryFallback,
        null,
      );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(appDb),
          brainPersistenceOwnerProvider.overrideWithValue(owner),
        ],
      );
      addTearDown(container.dispose);
      final erasure = container.read(privateDataErasureProvider);
      container.read(appDatabaseProvider);

      await expectLater(erasure.closeForErasure(), throwsA(isA<StateError>()));

      await expectLater(
        appDb.customSelect('SELECT 1').get(),
        throwsA(anything),
        reason: 'appDatabase yine kapatıldı',
      );
    },
  );

  test(
    'bozuk SQLCipher (yanlış anahtar, opened=true): sıfırlama düşmez',
    () async {
      final broken = AppDatabase.forTesting(
        OpenFailureTolerantLazyDatabase(() async => _BrokenCipherExecutor()),
      );
      await expectLater(
        broken.customSelect('SELECT 1').get(),
        throwsA(isA<StateError>()),
      );
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(broken)],
      );
      addTearDown(container.dispose);
      container.read(appDatabaseProvider);
      container.read(privateDataErasureProvider);
      final file = dbFile('lifeos_encrypted.sqlite');

      await wipe();

      expect(file.existsSync(), isFalse);
      expect(await FailureJournal.getWipeState(), 'completed');
    },
  );

  test('bozuk Hive kutusu dosyası: sıfırlama dosyayı siler, düşmez', () async {
    final hive = File('${fixture.path}/support/lifeos.hive')
      ..writeAsBytesSync(List<int>.generate(64, (i) => 255 - i));
    final main = dbFile('lifeos_encrypted.sqlite');

    await wipe();

    expect(hive.existsSync(), isFalse);
    expect(main.existsSync(), isFalse);
    expect(await FailureJournal.getWipeState(), 'completed');
  });
}
