// L2-056 — deleting one account takes only that account's kept chat photos.
// The real encrypted store, real files and the real start preparation; the
// accounts A and B and the guest use the same phone. Invented data only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/chat/chat_raw_drafts.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationDocumentsPath() async => '${root.path}/docs';
  @override
  Future<String?> getApplicationSupportPath() async => '${root.path}/support';
  @override
  Future<String?> getTemporaryPath() async => '${root.path}/cache';
}

class _Auth extends Fake implements AuthService {
  _Auth(this.id);
  String? id;
  @override
  AuthUser? get currentUser =>
      id == null ? null : AuthUser(id: id!, email: 'fake@example.com');
  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {}
  @override
  Future<void> signOut() async {
    id = null;
    ScopeService.setCurrentUserId(null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const a = 'user-a';
  const b = 'user-b';
  const guest = ScopeService.guestScope;

  late Directory root;
  late PathProviderPlatform previous;
  late Map<String, String> secure;
  late ProviderContainer container;

  Directory folder() =>
      Directory('${root.path}/cache/${AppTempFiles.chatDraftFolder}');
  File file(String name) => File('${folder().path}/$name');
  List<String> files() => [
    if (folder().existsSync())
      for (final f in folder().listSync())
        f.path.substring(f.parent.path.length + 1),
  ]..sort();

  /// The app starts (again): new process state, the same files.
  Future<void> start() async {
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    AccountDeletionService.resetPendingForTesting();
    final prep = await BootPreparation.run(
      transferGate: () async => TransferGateOutcome.proceed,
      onTransferGateProceed: () {},
      isMounted: () => true,
      hydrateAppearance: () => true,
      hydrateLocale: () => true,
    );
    expect(prep.status, BootPreparationStatus.completed);
  }

  /// A photo chosen in [scope], as the chat keeps it: a file and its draft.
  Future<void> keep(String scope, String name) async {
    folder().createSync(recursive: true);
    file(name).writeAsBytesSync([1, 2, 3]);
    expect(
      await ChatRawDraftStore().add(
        RawDraft(
          id: name,
          origin: RawDraftOrigin.photo,
          ownerRef: scope == guest ? guest : 'acct:$scope',
          at: DateTime(2026, 11, 18),
          file: name,
        ),
        scope: scope,
      ),
      isTrue,
    );
  }

  Future<void> keepOneEach() async {
    await keep(a, 'a.jpg');
    await keep(b, 'b.jpg');
    await keep(guest, 'g.jpg');
  }

  List<String?> drafts(String scope) => [
    for (final d in ChatRawDraftStore().load(scope: scope).drafts) d.file,
  ];

  /// [purgeScope] stands in for the erase of the records, to cut it.
  AccountDeletionService service({
    String? signedIn = a,
    PurgeScopeData? purgeScope,
    Future<void> Function()? outside,
  }) {
    ScopeService.setCurrentUserId(signedIn);
    container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(_Auth(signedIn)),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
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
            purgeFinanceOwner: (_) async => 0,
            purgeConsent: (_) async => true,
            deleteSyncKeys: (_) async {},
            purgeScopeData: purgeScope,
            cancelNotifications: outside ?? () async {},
            clearWidget: () async {},
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container.read(accountDeletionServiceProvider);
  }

  Future<Object?> rememberedAbout(String what) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getKeys().where((k) => k.contains(what)).toList();
  }

  void chmod(String mode, Directory dir) =>
      expect(Process.runSync('chmod', [mode, dir.path]).exitCode, 0);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = Directory.systemTemp.createTempSync('l2056_erase_');
    for (final name in ['docs', 'support', 'cache']) {
      Directory('${root.path}/$name').createSync();
    }
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
    HiveEncryptionService.disableDevFallbackForTesting = true;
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
        case 'delete':
          secure.remove(key);
        case 'deleteAll':
          secure.clear();
        case 'readAll':
          return Map.of(secure);
        case 'containsKey':
          return secure.containsKey(key);
      }
      return null;
    });
    await start();
  });

  tearDown(() async {
    if (folder().existsSync()) chmod('755', folder());
    ScopeService.setCurrentUserId(null);
    BackupLifecycle.debugResetForTesting();
    AccountErasureUi.resetForTesting();
    AccountDeletionService.resetPendingForTesting();
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previous;
    root.deleteSync(recursive: true);
  });

  test('the photos and drafts of B and the guest stay, those of A and a file '
      'no draft names go', () async {
    await keepOneEach();
    file('nobody.jpg').writeAsBytesSync([1]);
    final scratch = File('${root.path}/cache/scaled_x.jpg')
      ..writeAsBytesSync([1]);

    await service().deleteAccountAndWipe();

    expect(files(), ['b.jpg', 'g.jpg']);
    expect(scratch.existsSync(), isFalse, reason: 'goes as before');
    await start();
    expect(files(), ['b.jpg', 'g.jpg']);
    expect(drafts(a), isEmpty);
    expect(drafts(b), ['b.jpg']);
    expect(drafts(guest), ['g.jpg']);
    expect(await rememberedAbout('photos'), isEmpty);
  });

  test('erasing the guest area takes only the photos of the guest', () async {
    await keepOneEach();
    await service(signedIn: null).wipeLocalDevice();
    expect(files(), ['a.jpg', 'b.jpg']);
    expect(drafts(guest), isEmpty);
    expect(drafts(a), ['a.jpg']);
    expect(drafts(b), ['b.jpg']);
  });

  test('an erase cut before the drafts of A went is finished after the next '
      'start with the same result', () async {
    await keepOneEach();
    file('nobody.jpg').writeAsBytesSync([1]);
    final cut = service(purgeScope: (_) async => throw StateError('cut'));
    await expectLater(cut.deleteAccountAndWipe(), throwsStateError);
    expect(await FailureJournal.getWipeState(), 'account_gone:$a');
    expect(file('b.jpg').existsSync(), isTrue);
    expect(file('g.jpg').existsSync(), isTrue);

    await start();
    await service(signedIn: null).resolvePendingDeletion();

    expect(await FailureJournal.getWipeState(), 'completed');
    expect(files(), ['b.jpg', 'g.jpg']);
    expect(drafts(a), isEmpty);
    expect(drafts(b), ['b.jpg']);
    expect(drafts(guest), ['g.jpg']);
  });

  test('a photo of A that could not be deleted goes at the next start, the '
      'others stay', () async {
    await keepOneEach();
    chmod('555', folder());
    await service().deleteAccountAndWipe();
    expect(files(), ['a.jpg', 'b.jpg', 'g.jpg'], reason: 'set-up');
    expect(drafts(a), isEmpty);

    await start(); // still not deletable: the start is completed all the same
    expect(files(), ['a.jpg', 'b.jpg', 'g.jpg']);
    chmod('755', folder());
    await start();
    expect(files(), ['b.jpg', 'g.jpg']);
    expect(drafts(b), ['b.jpg']);
    expect(await rememberedAbout('photos'), isEmpty);
    expect(await rememberedAbout('erase'), isEmpty);
  });

  test('a mark left by an earlier version does not take the photos a draft '
      'still names', () async {
    await keep(b, 'b.jpg');
    file('nobody.jpg').writeAsBytesSync([1]);
    SharedPreferences.setMockInitialValues({
      'lifeos_temp_erase_before_ms': DateTime.now().millisecondsSinceEpoch,
    });
    await start();
    expect(files(), ['b.jpg']);
    expect(await rememberedAbout('erase'), isEmpty);
    expect(await rememberedAbout('photos'), isEmpty);
  });

  for (final broken in <Object>[
    '{broken',
    '{"d":"x"}',
    '{"d":["x"]}',
    '{"d":[{"f":7}]}',
    7,
  ]) {
    test('the drafts of B cannot be read ($broken): only the photos of A go; '
        'the rest is looked at again once they can', () async {
      await keepOneEach();
      file('nobody.jpg').writeAsBytesSync([1]);
      final key = HiveService.chatRawDraftsKeyFor(b);
      await HiveService.writeSecureSetting(key, broken);

      await service().deleteAccountAndWipe();
      expect(files(), ['b.jpg', 'g.jpg', 'nobody.jpg']);
      await start();
      expect(files(), ['b.jpg', 'g.jpg', 'nobody.jpg']);
      expect(HiveService.readSecureSetting(key), broken);

      await HiveService.writeSecureSetting(key, null);
      await keep(b, 'b.jpg');
      await start();
      expect(files(), ['b.jpg', 'g.jpg']);
      expect(await rememberedAbout('photos'), isEmpty);
    });
  }

  test('the drafts of B cannot be read and the photo of A could not be '
      'deleted: it goes at the next start all the same', () async {
    await keepOneEach();
    await HiveService.writeSecureSetting(
      HiveService.chatRawDraftsKeyFor(b),
      '{broken',
    );
    chmod('555', folder());
    await service().deleteAccountAndWipe();
    chmod('755', folder());
    await start();
    expect(files(), ['b.jpg', 'g.jpg']);
  });

  test('the drafts of A cannot be read: its photo goes, no draft names '
      'it', () async {
    await keepOneEach();
    await HiveService.writeSecureSetting(
      HiveService.chatRawDraftsKeyFor(a),
      '{broken',
    );
    await service().deleteAccountAndWipe();
    expect(files(), ['b.jpg', 'g.jpg']);
  });

  test('a full wipe empties the folder; what could not be deleted goes at '
      'the next start', () async {
    await keepOneEach();
    await SecureWipeService.wipeAllData();
    expect(files(), isEmpty);

    await start();
    await keepOneEach();
    chmod('555', folder());
    await SecureWipeService.wipeAllData();
    expect(files(), hasLength(3), reason: 'set-up');
    chmod('755', folder());
    await start();
    expect(files(), isEmpty);
    expect(await rememberedAbout('photos'), isEmpty);
    expect(await rememberedAbout('erase'), isEmpty);
  });

  test('the only person on the phone: everything goes', () async {
    await keep(a, 'a.jpg');
    await service().deleteAccountAndWipe();
    expect(files(), isEmpty);
  });
}
