// LIFE-232 · hesap rıza silmesinde dürüst sonuç: kapalı kutuda `true` DENMEZ,
// tamamlanmayan silme kuyruğa girer ve sonraki açılışta kendiliğinden yeniden
// denenir. Gerçek depo (Hive) ve SharedPreferences sahtesiyle.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/pending_purge.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';

class _NoRemote implements ConsentRemote {
  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) async {}

  @override
  Future<void> delete({required String account}) async {}
}

void main() {
  late Directory tempDir;
  const store = SecureSettingsConsentStore();
  const a = 'acct-a1';
  const b = 'acct-b1';
  final t0 = DateTime.utc(2026, 12, 4, 1);

  ConsentSnapshot initial() => ConsentSnapshot.empty
      .withGrant(ConsentPurpose.aiTransfer, at: t0, source: 't', accountId: a)
      .withGrant(ConsentPurpose.crashReport, at: t0, source: 't', accountId: a)
      .withGrant(ConsentPurpose.crashReport, at: t0, source: 't', accountId: b);

  ConsentService service() => ConsentService(
    store: store,
    remote: _NoRemote(),
    effects: const NoConsentEffects(),
    accountId: () => b,
    onSnapshot: (_) {},
    clock: () => t0,
  );

  Future<void> closeBox() => Hive.box<dynamic>('secure_settings').close();

  /// Sonraki açılış: Hive yeniden başlar (kutu dosyaları kalır).
  Future<void> relaunch() => HiveService.initForTesting(tempDir.path);

  /// Kuyruktaki ÖZETLER (damga `@ms` soyulur; damga ayrı testte denetlenir).
  Future<List<String>> queued() async => [
    for (final e
        in (await SharedPreferences.getInstance()).getStringList(
              PendingPurgeQueue.key,
            ) ??
            const <String>[])
      e.split('@').first,
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PendingPurgeQueue.prefs = SharedPreferences.getInstance;
    ConsentService.debugResetQueues();
    tempDir = await Directory.systemTemp.createTemp('lifeos_purge_honesty_');
    await HiveService.initForTesting(tempDir.path);
    expect(await store.write(initial()), isTrue);
    expect(await store.writeSyncedScope(a, 'normal'), isTrue);
  });

  tearDown(() async {
    PendingPurgeQueue.prefs = SharedPreferences.getInstance;
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  group('depo: kapalı kutuda silme doğrulanamaz', () {
    test('kutu KAPALI ve diskte dosya var: purgeAccount false ("silindi" '
        'denmez)', () async {
      await closeBox();
      expect(HiveService.isSecureSettingsOpen, isFalse);
      expect(HiveService.secureSettingsOnDisk, isTrue);
      expect(await store.purgeAccount(a), isFalse);
    });

    test(
      'kutu kapalı ve diskte dosya YOK: silinecek bir şey de yok, true',
      () async {
        await Hive.box<dynamic>('secure_settings').deleteFromDisk();
        expect(HiveService.secureSettingsOnDisk, isFalse);
        expect(await store.purgeAccount(a), isTrue);
      },
    );

    test('kutu açık: normal silme true, başka hesap kalır', () async {
      expect(await store.purgeAccount(a), isTrue);
      expect(
        store.read().history(ConsentPurpose.aiTransfer, accountId: a),
        isEmpty,
      );
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: b),
        isTrue,
      );
      expect(store.readSyncedScope(a), isNull);
    });

    test('knownAccounts: açıkken olay + eşitleme hesapları; kapalı ve diskte '
        'veri varsa null (bilinmiyor); kapalı ve boşsa boş küme', () async {
      expect(store.knownAccounts(), {a, b});
      await closeBox();
      expect(store.knownAccounts(), isNull);
    });

    test('yalnız sıkıştırma dosyası (.hivec) kalmışsa da diskte veri var '
        'sayılır: purgeAccount false', () async {
      await closeBox();
      final live = File('${tempDir.path}/secure_settings.hive');
      live.renameSync('${tempDir.path}/secure_settings.hivec');
      expect(live.existsSync(), isFalse);
      expect(HiveService.secureSettingsOnDisk, isTrue);
      expect(await store.purgeAccount(a), isFalse);
    });

    test('bilinmeyen (yeni) şemalı geçerli kayıt okunamaz sayılmaz: eşleşmeyen '
        'girdi kuyruktan düşer', () async {
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.recordsKey,
        '{"v":99,"log":[{"acct":"acct-zzz"}]}',
      );
      await PendingPurgeQueue.add('acct-zzz');
      expect(store.hasUnreadableRecords, isFalse);
      expect(await service().retryPendingPurges(), 0);
      expect(await queued(), isEmpty);
    });

    test('knownAccounts: kutu kapalı ve diskte dosya yok → boş küme', () async {
      await Hive.box<dynamic>('secure_settings').deleteFromDisk();
      expect(store.knownAccounts(), isEmpty);
    });
  });

  group('servis: kuyruk ve yeniden deneme', () {
    test('silme yapılamadı: false döner, kuyruğa ÖZET yazılır (kimlik düz '
        'metin değil)', () async {
      await closeBox();
      expect(await service().purgeAccount(a), isFalse);
      final q = await queued();
      expect(q, [PendingPurgeQueue.digest(a)]);
      expect(
        q.any((e) => e.contains(a)),
        isFalse,
        reason: 'hesap kimliği düz SharedPreferences\'a yazılmaz',
      );
    });

    test(
      'silme başarılı: kuyruğa bir şey girmez; eski bekleyen kayıt silinir',
      () async {
        await PendingPurgeQueue.add(a);
        expect(await service().purgeAccount(a), isTrue);
        expect(await queued(), isEmpty);
      },
    );

    test('kutu hâlâ kapalıyken yeniden deneme: kuyruk korunur, hiçbir şey '
        'silinmiş sayılmaz', () async {
      await closeBox();
      final s = service();
      await s.purgeAccount(a);
      expect(await s.retryPendingPurges(), 1, reason: 'bekleyen: 1');
      expect(await queued(), [PendingPurgeQueue.digest(a)]);
    });

    test(
      'sonraki açılışta kutu açılınca kendiliğinden yeniden dener: hesabın '
      'olayları + eşitleme kaydı silinir, kuyruk boşalır, başka hesap kalır',
      () async {
        await closeBox();
        await service().purgeAccount(a);
        await relaunch(); // yeni açılış
        expect(
          store.read().history(ConsentPurpose.aiTransfer, accountId: a),
          isNotEmpty,
          reason: 'önkoşul: silme gerçekten yapılmamıştı',
        );
        final s = service();
        expect(await s.retryPendingPurges(), 0, reason: 'bekleyen kalmadı');
        expect(
          store.read().history(ConsentPurpose.aiTransfer, accountId: a),
          isEmpty,
        );
        expect(store.readSyncedScope(a), isNull);
        expect(
          store.read().isGranted(ConsentPurpose.crashReport, accountId: b),
          isTrue,
        );
        expect(await queued(), isEmpty);
      },
    );

    test(
      'kayıtta böyle bir hesap yoksa (zaten silinmiş) kuyruk girdisi düşer',
      () async {
        await PendingPurgeQueue.add('acct-zzz');
        expect(await service().retryPendingPurges(), 0);
        expect(await queued(), isEmpty);
      },
    );

    test('okunamayan ham kayıt varsa eşleşmeyen girdi KUYRUKTA kalır (hesabı '
        'taşıyor olabilir)', () async {
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.recordsKey,
        '{"v":2,"log":[{"acct":"acct-zzz","p":',
      );
      await PendingPurgeQueue.add('acct-zzz');
      expect(store.hasUnreadableRecords, isTrue);
      expect(await service().retryPendingPurges(), 1);
      expect(await queued(), [PendingPurgeQueue.digest('acct-zzz')]);
    });

    test('yeniden denemede silme yine başarısızsa (yazılamıyor) girdi kuyrukta '
        'KALIR, sayı bekleyeni gösterir', () async {
      final mem = InMemoryConsentStore(initial: initial());
      final s = ConsentService(
        store: mem,
        remote: _NoRemote(),
        effects: const NoConsentEffects(),
        accountId: () => b,
        onSnapshot: (_) {},
      );
      await PendingPurgeQueue.add(a);
      mem.failWrites = true;
      expect(await s.retryPendingPurges(), 1);
      expect(await queued(), [PendingPurgeQueue.digest(a)]);
      expect(
        mem.read().history(ConsentPurpose.aiTransfer, accountId: a),
        isNotEmpty,
      );
      mem.failWrites = false;
      expect(await s.retryPendingPurges(), 0);
      expect(await queued(), isEmpty);
      expect(
        mem.read().history(ConsentPurpose.aiTransfer, accountId: a),
        isEmpty,
      );
    });

    test('depo atarsa (kapalı kutu dışı beklenmeyen hata) silindi denmez ve '
        'kuyruğa girer', () async {
      final s = ConsentService(
        store: _ThrowingPurgeStore(),
        remote: _NoRemote(),
        effects: const NoConsentEffects(),
        accountId: () => b,
        onSnapshot: (_) {},
      );
      expect(await s.purgeAccount(a), isFalse);
      expect(await queued(), [PendingPurgeQueue.digest(a)]);
    });
  });

  group('kuyruk damgası: yeniden girişten sonraki rıza silinmez', () {
    final tNew = t0.add(const Duration(hours: 5));

    /// Silme kutu kapalıyken kuyruğa girer (damga t0), sonra aynı hesap
    /// yeniden giriş yapıp rıza verir, uygulama yeniden açılır.
    Future<void> queueThenRegrant() async {
      await closeBox();
      expect(await service().purgeAccount(a), isFalse);
      await relaunch();
      expect(
        await store.write(
          store.read().withGrant(
            ConsentPurpose.aiTransfer,
            at: tNew,
            source: 'relogin',
            accountId: a,
          ),
        ),
        isTrue,
      );
      expect(await store.writeSyncedScope(a, 'normal'), isTrue);
    }

    test('(a) yeniden giriş + yeni rıza sonrası yeniden deneme yeni rızayı '
        'SİLMEZ', () async {
      await queueThenRegrant();
      expect(await service().retryPendingPurges(), 0);
      final h = store.read().history(ConsentPurpose.aiTransfer, accountId: a);
      expect(h.length, 1, reason: 'yalnız yeni olay kalır');
      expect(h.single.decidedAt, tNew);
      expect(
        store.read().isGranted(ConsentPurpose.aiTransfer, accountId: a),
        isTrue,
      );
      expect(store.readSyncedScope(a), 'normal', reason: 'yeni karara ait');
      expect(await queued(), isEmpty);
    });

    test('(b) damgadan ESKİ olaylar yine silinir (diğer amaçlar dahil); '
        'başka hesap kalır', () async {
      await queueThenRegrant();
      await service().retryPendingPurges();
      expect(
        store.read().history(ConsentPurpose.crashReport, accountId: a),
        isEmpty,
      );
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: b),
        isTrue,
      );
    });

    test('eski biçimli (damgasız) girdi: önceki davranış, hesabın TÜM olayları '
        'silinir', () async {
      await closeBox();
      final p = await SharedPreferences.getInstance();
      await p.setStringList(PendingPurgeQueue.key, [
        PendingPurgeQueue.digest(a),
      ]);
      await relaunch();
      expect(await service().retryPendingPurges(), 0);
      expect(
        store.read().history(ConsentPurpose.aiTransfer, accountId: a),
        isEmpty,
      );
    });

    test(
      'kuyruğa girdi damgalı yazılır ve yeniden add ilk damgayı korur',
      () async {
        await PendingPurgeQueue.add(a, at: t0);
        await PendingPurgeQueue.add(a, at: tNew);
        final raw = (await SharedPreferences.getInstance()).getStringList(
          PendingPurgeQueue.key,
        );
        expect(raw, [
          '${PendingPurgeQueue.digest(a)}@${t0.millisecondsSinceEpoch}',
        ]);
      },
    );
  });

  test('açılış bağı (kaynak tripwire): BootScreen bekleyen silmeleri yeniden '
      'dener', () {
    final src = File(
      'lib/features/system/recovery/boot_screen.dart',
    ).readAsStringSync();
    expect(src, contains('retryPendingPurges()'));
  });
}

class _ThrowingPurgeStore extends InMemoryConsentStore {
  @override
  Future<bool> purgeAccount(String account) async => throw StateError('depo');
}
