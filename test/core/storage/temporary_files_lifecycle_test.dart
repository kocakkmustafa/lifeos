import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

// L2-021 · geçici dosyaların ve yana alınan klasörlerin yaşam döngüsü.
//
// Klasörler iki platformun düzeniyle kurulur; eklentilerin yazdığı adlar
// `pubspec.lock` sürümlerinin kaynağından alınmıştır.

class _Paths extends PathProviderPlatform {
  _Paths(this.documents, this.cache, this.support);
  final Directory documents;
  final Directory cache;
  final Directory support;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
  @override
  Future<String?> getApplicationSupportPath() async => support.path;
}

class _Live implements TransferLiveData {
  @override
  Future<void> close() async {}
  @override
  Future<void> reopen() async {}
}

class _Keys implements TransferKeyStore {
  _Keys(this.map);
  final Map<String, String> map;
  @override
  Future<Map<String, String>> readTransferKeys() async => Map.of(map);
  @override
  Future<String?> read(String name) async => map[name];
  @override
  Future<void> write(String name, String value) async => map[name] = value;
  @override
  Future<void> delete(String name) async => map.remove(name);
}

/// Silmeyi onaylayan sunucu.
class _Auth extends Fake implements AuthService {
  int deleted = 0;
  @override
  AuthUser? get currentUser =>
      const AuthUser(id: 'user-a', email: 'fake@example.com');
  @override
  Future<void> deleteAccount({String? idempotencyKey}) async => deleted++;
  int signedOut = 0;
  @override
  Future<void> signOut() async => signedOut++;
}

const _sentinel = 'ornek-profil-adi-123';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory root;
  late Directory documents;
  late Directory support;
  late Directory cache;
  late Directory tmp;
  late PathProviderPlatform previous;
  late Map<String, String> secure;

  void layout(TargetPlatform platform) {
    debugDefaultTargetPlatformOverride = platform;
    final ios = platform == TargetPlatform.iOS;
    documents = Directory(p.join(root.path, ios ? 'Documents' : 'app_flutter'))
      ..createSync(recursive: true);
    support = Directory(
      p.join(root.path, ios ? 'Library/Application Support' : 'files'),
    )..createSync(recursive: true);
    cache = Directory(p.join(root.path, ios ? 'Library/Caches' : 'cache'))
      ..createSync(recursive: true);
    tmp = Directory(p.join(root.path, 'tmp'))..createSync(recursive: true);
    PathProviderPlatform.instance = _Paths(documents, cache, support);
  }

  /// Bir gün önce yazılmış dosya (başka uygulama artık okumuyor).
  File old(Directory dir, String name) {
    final f = File(p.join(dir.path, name))
      ..createSync(recursive: true)
      ..writeAsStringSync(_sentinel);
    f.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 1)));
    return f;
  }

  /// Üretimdeki açılış hazırlığının kendisi (elle kopya değil).
  Future<void> nextStart() async {
    final container = ProviderContainer();
    try {
      final prep = await BootPreparation.run(
        transferGate: () async => TransferGateOutcome.proceed,
        onTransferGateProceed: () {},
        isMounted: () => true,
        hydrateAppearance: () => container
            .read(appearancePreferencesProvider.notifier)
            .hydrateFromStorage(),
        hydrateLocale: () => container
            .read(localePreferencesProvider.notifier)
            .hydrateFromStorage(),
      );
      expect(prep.status, BootPreparationStatus.completed);
    } finally {
      container.dispose();
    }
    await HiveService.closeForTransfer();
  }

  /// [dir] altında örnek değeri düz metin olarak taşıyan dosyalar.
  List<String> readable(Directory dir) => [
    if (dir.existsSync())
      for (final f in dir.listSync(recursive: true).whereType<File>())
        if (latin1.decode(f.readAsBytesSync()).contains(_sentinel))
          p.relative(f.path, from: root.path),
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
    root = Directory.systemTemp.createTempSync('lifeos_temp_files_');
    previous = PathProviderPlatform.instance;
    secure = {};
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = Map<Object?, Object?>.from(
        (call.arguments as Map?) ?? const {},
      );
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
          return null;
        case 'delete':
          secure.remove(key);
          return null;
        case 'deleteAll':
          secure.clear();
          return null;
        case 'readAll':
          return Map.of(secure);
        default:
          return null;
      }
    });
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    root.deleteSync(recursive: true);
  });

  /// Anahtarı kayıtlı olmayan yerel kutuların üzerine GERÇEK geri yükleme.
  Future<TransferRestoreResult> restoreOverLocalBoxes() async {
    final dbKey = base64Encode(List<int>.generate(32, (i) => i));
    final oldDocs = Directory(p.join(root.path, 'src_docs'))..createSync();
    final oldSupport = Directory(p.join(root.path, 'src_sup'))..createSync();
    final db = sqlite3.open(p.join(oldDocs.path, 'lifeos_encrypted.sqlite'));
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(dbKey)}'");
    db.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT)');
    db.execute('PRAGMA user_version = 22');
    db.close();
    final code = TransferCode.generate(Random(3));
    final package =
        await TransferExportService(
          documentsDir: oldDocs,
          supportDir: oldSupport,
          keyStore: _Keys({
            TransferKeys.activeIdName: 'v1',
            '${TransferKeys.dbKeyPrefix}v1': dbKey,
            TransferKeys.hiveKeyName: base64Url.encode(
              List<int>.generate(32, (i) => 200 - i),
            ),
          }),
          live: _Live(),
          appVersion: '1.0.0+1',
          workDir: Directory(p.join(root.path, 'src_work'))..createSync(),
        ).export(
          code: code,
          outputDir: Directory(p.join(root.path, 'src_out'))..createSync(),
        );

    Hive.init(support.path);
    final meta = await Hive.openBox<dynamic>('app_meta');
    await meta.put('userProfile', {'name': _sentinel});
    await meta.close();
    File(
      p.join(documents.path, 'lifeos_encrypted.sqlite'),
    ).writeAsBytesSync(List<int>.filled(4096, 7));

    return TransferRestoreService(
      documentsDir: documents,
      supportDir: support,
      keyStore: _Keys(secure),
      live: _Live(),
      afterKeysWritten: () {},
    ).restore(package: package, code: code);
  }

  test('tam silme yana alınan klasörleri de kapsar', () async {
    layout(TargetPlatform.android);
    final result = await restoreOverLocalBoxes();
    expect(result.setAside, contains('app_meta.hive'));
    expect(result.setAside, contains('lifeos_encrypted.sqlite'));
    expect(readable(support), hasLength(1), reason: 'kurulum: kutu yanda');
    for (final dir in [result.yanaDocuments!, result.yanaSupport!]) {
      final record = File(p.join(dir.path, SetAsideFolders.completedName));
      expect(record.existsSync(), isTrue, reason: 'bitiş kaydı');
    }

    await SecureWipeService.wipeAllData();

    expect(readable(support), isEmpty);
    expect(
      [
        ...documents.listSync(),
        ...support.listSync(),
      ].map((e) => p.basename(e.path)).where((n) => n.startsWith('lifeos_y')),
      isEmpty,
    );
  });

  test('iOS düzeni: tam silme iki geçici klasörü de boşaltır', () async {
    layout(TargetPlatform.iOS);
    old(tmp, 'lifeos-health-report.pdf');
    old(tmp, 'lifeos_export_entries_all_x.csv');
    old(tmp, 'image_picker_0F1E.jpg');
    old(tmp, 'com.example.app-Inbox/ekstre.csv');
    old(cache, 'zreport_1.m4a');

    await SecureWipeService.wipeAllData();

    expect(readable(cache), isEmpty);
    expect(readable(tmp), isEmpty);
    expect(tmp.existsSync(), isTrue, reason: 'sistem klasörü yerinde kalır');
  });

  test('tam silme sürdürme işaretini ve hazırlık klasörünü de siler; '
      'başka adlara dokunmaz', () async {
    layout(TargetPlatform.android);
    old(support, 'tasima_geri_yukleme.json');
    old(support, 'tasima_hazirlik_123/lifeos.hive');
    old(support, 'lifeos.hive.tmp');
    old(documents, 'lifeos_encrypted.sqlite.tmp');
    old(documents, 'lifeos_yana_notlarim/kendi_dosyam.txt');
    old(documents, 'kendi_dosyam.txt');

    await SecureWipeService.wipeAllData();

    expect(readable(support), isEmpty);
    expect(
      readable(documents),
      unorderedEquals([
        'app_flutter/lifeos_yana_notlarim/kendi_dosyam.txt',
        'app_flutter/kendi_dosyam.txt',
      ]),
    );
  });

  test('beklenmeyen klasör düzeninde iOS tmp TAHMİN edilmez', () {
    layout(TargetPlatform.iOS);
    expect(AppTempFiles.iosTmp(cache)!.path, tmp.path);
    expect(AppTempFiles.iosTmp(Directory('${root.path}/cache')), isNull);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(AppTempFiles.iosTmp(cache), isNull);
  });

  test('biten geri yükleme yana alınan klasörlere bitiş kaydı yazar; '
      'bırakılan geri yükleme yazmaz', () async {
    layout(TargetPlatform.android);
    final result = await restoreOverLocalBoxes();
    for (final dir in [result.yanaDocuments!, result.yanaSupport!]) {
      expect(
        File(p.join(dir.path, SetAsideFolders.completedName)).existsSync(),
        isTrue,
      );
    }

    final yana = Directory(p.join(support.path, 'lifeos_yana_2026-01-01'))
      ..createSync();
    File(
      p.join(support.path, SetAsideFolders.restoreMarkerName),
    ).writeAsStringSync(
      jsonEncode({
        'state': 'placing',
        'staging': 'tasima_hazirlik_1',
        'yana': 'lifeos_yana_2026-01-01',
        'createdAt': '2026-01-01T00:00:00Z',
      }),
    );
    await TransferRestoreService(
      documentsDir: documents,
      supportDir: support,
      keyStore: _Keys(secure),
      live: _Live(),
      afterKeysWritten: () {},
    ).abandonPending();
    expect(yana.listSync(), isEmpty);
  });

  test(
    'kullanım bitince yalnız listedeki seçim/kayıt dosyası silinir',
    () async {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        layout(platform);
        final used = [
          old(cache, 'zreport_1.m4a'),
          if (platform == TargetPlatform.iOS) ...[
            old(tmp, 'com.example.app-Inbox/ekstre.csv'),
            old(tmp, 'image_picker_0F1E.jpg'),
          ] else
            old(cache, '1b4e28ba-2fa1-31d2-883f-0016d3cca427/ekstre.csv'),
        ];
        final kept = [
          old(
            documents,
            'ekstre.csv',
          ), // masaüstünde kullanıcının kendi dosyası
          old(cache, 'share/lifeos-health-report.pdf'),
          old(cache, 'lifeos_migration_journal.jsonl'),
        ];
        for (final f in [...used, ...kept]) {
          await AppTempFiles.deleteAfterUse(f.path);
        }
        await AppTempFiles.deleteAfterUse(null);
        await AppTempFiles.deleteAfterUse(p.join(cache.path, 'yok.m4a'));
        expect(used.where((f) => f.existsSync()), isEmpty);
        expect(kept.every((f) => f.existsSync()), isTrue);
      }
    },
  );

  test('öne gelince yalnız süresi dolmuş paylaşım kopyası silinir; süren '
      'kayıt ve seçim kalır', () async {
    layout(TargetPlatform.android);
    final shared = old(cache, 'share/lifeos-health-report.pdf');
    final recording = old(cache, 'zreport_1.m4a');
    final picked = old(cache, 'scaled_foto.jpg');
    await AppTempFiles.sweepShared();
    expect(shared.existsSync(), isFalse);
    expect(recording.existsSync(), isTrue);
    expect(picked.existsSync(), isTrue);
  });

  test('L2-056: a kept chat photo stays at the next start, goes with '
      'account deletion and after it with deleteAfterUse', () async {
    layout(TargetPlatform.android);
    final kept = old(cache, '${AppTempFiles.chatDraftFolder}/a.jpg');
    final picked = old(cache, 'scaled_foto.jpg');
    await AppTempFiles.sweepAtStart();
    expect(kept.existsSync(), isTrue);
    expect(picked.existsSync(), isFalse);
    expect(
      AppTempFiles.covers('${AppTempFiles.chatDraftFolder}/a.jpg'),
      isTrue,
    );
    await AppTempFiles.deleteAfterUse(kept.path);
    expect(kept.existsSync(), isFalse);
    final again = old(cache, '${AppTempFiles.chatDraftFolder}/b.jpg');
    await AppTempFiles.eraseListed(cacheDir: cache);
    expect(again.existsSync(), isFalse);
  });

  test('taşıma paketi öne gelince kalır (ekran hâlâ sunuyor), sonraki '
      'açılışta gider', () async {
    layout(TargetPlatform.android);
    final package = old(cache, 'lifeos_tasima_cikti/paket.lxt');
    await AppTempFiles.sweepShared();
    expect(package.existsSync(), isTrue);
    await AppTempFiles.sweepAtStart();
    expect(package.existsSync(), isFalse);
  });

  group('silinemeyen girdi', () {
    /// İçi silinemeyen klasör (izin 0555); [release] geri açar.
    late List<String> locked;
    void chmod(String mode, String path) =>
        expect(Process.runSync('chmod', [mode, path]).exitCode, 0);
    void lock(Directory dir) {
      locked.add(dir.path);
      chmod('555', dir.path);
    }

    void release() {
      for (final path in locked) {
        if (Directory(path).existsSync()) chmod('755', path);
      }
      locked = [];
    }

    setUp(() => locked = []);
    tearDown(release);

    test('tam silme yine tamamlanır; listedeki sonraki açılışta silinir, '
        'yabancı girdi hata sayılmaz', () async {
      layout(TargetPlatform.iOS);
      final db = old(documents, 'lifeos_encrypted.sqlite');
      final box = old(support, 'app_meta.hive');
      final listed = old(tmp, 'com.example.app-Inbox/ekstre.csv');
      final fresh = File(p.join(cache.path, 'share', 'lifeos-rapor.pdf'))
        ..createSync(recursive: true)
        ..writeAsStringSync(_sentinel);
      final foreign = old(tmp, 'sistem/durum');
      final aside = old(support, 'lifeos_yana_2026-12-01/app_meta.hive');
      final other = old(tmp, 'image_picker_1.jpg');
      secure['lifeos_db_key_v1'] = 'synthetic';
      for (final f in [listed, fresh, foreign, aside]) {
        lock(f.parent);
      }

      await SecureWipeService.wipeAllData();

      expect(await FailureJournal.getWipeState(), 'completed');
      expect(db.existsSync() || box.existsSync(), isFalse);
      expect(secure, isEmpty);
      expect(other.existsSync(), isFalse, reason: 'hatadan sonra sürer');
      expect(listed.existsSync() && aside.existsSync(), isTrue);

      await nextStart(); // hâlâ silinemiyor: açılış yine tamamlanır
      expect(listed.existsSync() && aside.existsSync(), isTrue);

      release();
      await nextStart();
      expect(listed.existsSync(), isFalse);
      expect(fresh.existsSync(), isFalse, reason: 'silme süreyi beklemez');
      expect(aside.existsSync(), isFalse);
      expect(foreign.existsSync(), isTrue, reason: 'listede değil');
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((k) => k.contains('erase')),
        isEmpty,
        reason: 'iş bitince hatırlanan bir şey kalmaz',
      );
    });

    test('tek klasör silinemezse öbür yana alınanlar yine silinir', () async {
      layout(TargetPlatform.android);
      final stuck = old(support, 'lifeos_yana_2026-12-01/app_meta.hive');
      final free = [
        old(support, 'lifeos_yana_2026-12-02/app_meta.hive'),
        old(documents, 'lifeos_yana_2026-12-01/brain.sqlite'),
      ];
      lock(stuck.parent);
      await SecureWipeService.wipeAllData();
      expect(stuck.existsSync(), isTrue);
      expect(free.where((f) => f.existsSync()), isEmpty);

      // Silmeden sonraki yeni bir geri yüklemenin klasörü hatırlananlardan
      // değildir.
      final later = old(support, 'lifeos_yana_2026-12-01_2/app_meta.hive');
      release();
      await nextStart();
      expect(stuck.existsSync(), isFalse);
      expect(later.existsSync(), isTrue);
    });
  });

  test('hatırlanan ad, onu atlayan sonraki bir hesap silmede '
      'unutulmaz', () async {
    layout(TargetPlatform.android);
    final aside = old(support, 'lifeos_yana_2026-12-01/app_meta.hive');
    void chmod(String mode) =>
        Process.runSync('chmod', [mode, aside.parent.path]);
    chmod('555');
    addTearDown(() {
      if (aside.parent.existsSync()) chmod('755');
    });
    await SecureWipeService.wipeAllData();
    await SetAsideFolders.eraseForOwner();
    expect(aside.existsSync(), isTrue);
    chmod('755');
    await nextStart();
    expect(aside.existsSync(), isFalse);
  });

  test('sunucu yanıtından sonra kesilen hesap silme sonraki açılışta '
      'telefonda biter', () async {
    layout(TargetPlatform.android);
    final db = old(documents, 'lifeos_encrypted.sqlite');
    final box = old(support, 'app_meta.hive');
    final shared = old(cache, 'share/lifeos-health-report.pdf');
    secure['lifeos_db_key_v1'] = 'synthetic';
    ScopeService.setCurrentUserId('user-a');
    addTearDown(() {
      ScopeService.setCurrentUserId(null);
      AccountErasureUi.resetForTesting();
    });
    // Süreç, sunucu yanıtından sonraki ilk yerel adımda durur.
    final stopped = Completer<void>();
    final auth = _Auth();
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => [
              for (final provider in ProviderId.values)
                ProviderDeletionReceipt(
                  provider: provider,
                  localDenyDurable: true,
                  runtimeDenied: true,
                  secureBytesRemoved: true,
                  bindingRemoved: true,
                  retryFrom: ProviderDeletionPhase.complete,
                ),
            ],
            cancelNotifications: () {
              stopped.complete();
              return Completer<void>().future;
            },
            // It stays stopped, however long the rest of this file takes.
            clearLimit: const Duration(days: 1),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    unawaited(
      container.read(accountDeletionServiceProvider).deleteAccountAndWipe(),
    );
    await stopped.future;
    expect(auth.deleted, 1);
    expect(db.existsSync() && box.existsSync(), isTrue);

    await nextStart();
    // The cold start step never acts on an account deletion's own marker;
    // the app's start call finishes it, without asking the server again.
    expect(await FailureJournal.getWipeState(), 'account_gone:user-a');
    expect(db.existsSync(), isTrue);
    AccountDeletionService.resetPendingForTesting();
    final next = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            cancelNotifications: () async {},
            clearWidget: () async {},
            // The stand-in files are no real database: nobody else is here.
            othersHaveData: () async => false,
          ),
        ),
      ],
    );
    addTearDown(next.dispose);
    await next.read(accountDeletionServiceProvider).resolvePendingDeletion();

    expect(await FailureJournal.getWipeState(), 'completed');
    expect(auth.signedOut, 1);
    expect(db.existsSync() || readable(support).isNotEmpty, isFalse);
    expect(shared.existsSync(), isFalse);
    expect(secure.containsKey('lifeos_db_key_v1'), isFalse);
    expect(auth.deleted, 1, reason: 'sunucuya ikinci istek gitmez');
  });

  test('canlı veride kesilen silme sonraki açılışta biter', () async {
    layout(TargetPlatform.android);
    // Veri tabanı adında bir klasör silmeyi durdurur (kesinti).
    old(documents, 'brain.sqlite/x');
    final aside = old(support, 'lifeos_yana_2026-12-01/app_meta.hive');
    final marker = old(support, SetAsideFolders.restoreMarkerName);
    await expectLater(SecureWipeService.wipeAllData(), throwsA(anything));
    expect(await FailureJournal.getWipeState(), 'started');
    expect(marker.existsSync(), isFalse, reason: 'geri yükleme sürmez');
    expect(aside.existsSync(), isTrue, reason: 'canlı veriden sonra gelir');

    Directory(
      p.join(documents.path, 'brain.sqlite'),
    ).deleteSync(recursive: true);
    await nextStart();
    expect(aside.existsSync(), isFalse);
    expect(await FailureJournal.getWipeState(), 'completed');
  });

  group('sonraki açılış', () {
    test('kesilmiş geri yüklemenin hazırlık klasörü gider; işareti varsa '
        'kalır', () async {
      layout(TargetPlatform.android);
      final marker = old(support, SetAsideFolders.restoreMarkerName);
      final staging = old(support, 'tasima_hazirlik_1/lifeos.hive');
      final partial = old(documents, 'lifeos_encrypted.sqlite.tmp');
      await nextStart();
      expect(staging.existsSync() && partial.existsSync(), isTrue);
      marker.deleteSync();
      await nextStart();
      expect(staging.existsSync() || partial.existsSync(), isFalse);
    });

    test('saat yarım saat geri alınınca taze paylaşım kopyası kalır', () async {
      layout(TargetPlatform.android);
      final file = old(cache, 'share/a.pdf')
        ..setLastModifiedSync(DateTime.now());
      final back = DateTime.now().subtract(const Duration(minutes: 31));
      await AppTempFiles.sweepAtStart(now: back);
      expect(file.existsSync(), isTrue);
      await AppTempFiles.sweepAtStart(
        now: DateTime.now().subtract(const Duration(days: 2)),
      );
      expect(file.existsSync(), isFalse);
    });

    test('az önce paylaşılan kopya kalır, süresi dolunca gider', () async {
      layout(TargetPlatform.android);
      for (final name in ['share_plus/a.zip', 'share/b.pdf']) {
        File(p.join(cache.path, name))
          ..createSync(recursive: true)
          ..writeAsStringSync(_sentinel);
      }
      await nextStart();
      expect(readable(cache), hasLength(2), reason: 'hâlâ okunuyor olabilir');

      await AppTempFiles.sweepAtStart(
        now: DateTime.now().add(AppTempFiles.shareGrace),
      );
      expect(readable(cache), isEmpty);
    });

    test('listede olmayan dosya, yana alınan klasör ve canlı veri '
        'yerinde kalır', () async {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        layout(platform);
        final kept = [
          old(cache, 'lifeos_migration_journal.jsonl'),
          old(cache, 'WebView/durum'),
          old(tmp, 'lifeosAbCdEf/flutter_assets/a.json'),
          old(tmp, 'etilqs_1'),
          old(documents, 'lifeos_yana_2026-12-01/lifeos_encrypted.sqlite'),
          old(support, 'lifeos_yana_2026-12-01/app_meta.hive'),
          old(documents, 'lifeos_backups/yedek.json'),
          old(documents, 'lifeos-rapor.pdf'),
        ];
        await nextStart();
        for (final f in kept) {
          expect(f.existsSync(), isTrue, reason: f.path);
        }
      }
    });

    test('Android: paylaşılan ZIP kopyası kalmaz', () async {
      layout(TargetPlatform.android);
      old(cache, 'share_plus/lifeos-veri-2026-12-01.zip');
      await nextStart();
      expect(readable(cache), isEmpty);
    });

    test('Android: paylaşılan PDF, CSV ve JSON kopyası kalmaz', () async {
      layout(TargetPlatform.android);
      old(cache, 'share/lifeos-health-report.pdf');
      old(cache, 'share/lifeos_export_entries_all_x.csv');
      old(cache, 'share/lifeos_export_entries_all_x.json');
      await nextStart();
      expect(readable(cache), isEmpty);
    });

    test('Android: seçilen dosya ve fotoğraf kopyası kalmaz', () async {
      layout(TargetPlatform.android);
      old(cache, '1b4e28ba-2fa1-31d2-883f-0016d3cca427/ekstre.csv');
      old(cache, '7c9e6679-7425-40de-944b-e07fc1f90ae7/foto.jpg');
      old(cache, 'scaled_foto.jpg');
      old(cache, '7c9e6679-7425-40de-944b-e07fc1f90ae71234567890.jpg');
      await nextStart();
      expect(readable(cache), isEmpty);
    });

    test('iOS: paylaşılan, seçilen ve içe alınan kopyalar kalmaz', () async {
      layout(TargetPlatform.iOS);
      old(tmp, 'lifeos-health-report.pdf');
      old(tmp, 'lifeos_export_entries_all_x.csv');
      old(tmp, 'image_picker_0F1E.jpg');
      old(tmp, 'com.example.app-Inbox/ekstre.csv');
      await nextStart();
      expect(readable(tmp), isEmpty);
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      test('${platform.name}: Z-Rapor ses dosyası kalmaz', () async {
        layout(platform);
        old(cache, 'zreport_1766400000000.m4a');
        await nextStart();
        expect(readable(cache), isEmpty);
      });
    }
  });
}
