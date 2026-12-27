// L2-067 — a guest on a phone that has just been set up: a thing and a cost of
// it told in the chat, and the cost stands in the Records list of the thing,
// also after a restart. The storage is opened by the app's own start
// (BootPreparation.run) and the ports by the real start of the write gate; no
// test here opens a box by hand. Invented values only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/story_origin_memory.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  String _dir(String name) =>
      (Directory('${root.path}/$name')..createSync()).path;
  @override
  Future<String?> getApplicationDocumentsPath() async => _dir('documents');
  @override
  Future<String?> getTemporaryPath() async => _dir('cache');
  @override
  Future<String?> getApplicationSupportPath() async => _dir('support');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late PathProviderPlatform previous;
  late AppDatabase db;
  late ConfirmStrip strip;
  final now = DateTime(2026, 12, 24, 21);

  /// The start of the app as the boot screen runs it: the storage, the main
  /// database (a file, so a restart reads it again), the write gate; then the
  /// strip the chat builds.
  Future<void> start() async {
    final prep = await BootPreparation.run(
      transferGate: () async => TransferGateOutcome.proceed,
      onTransferGateProceed: () {},
      isMounted: () => true,
      hydrateAppearance: () => true,
      hydrateLocale: () => true,
    );
    expect(prep.status, BootPreparationStatus.completed);
    // The open of the main database makes the local data key at the first
    // start; the database of this test is not encrypted, so it is asked here.
    await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    db = AppDatabase.forTesting(NativeDatabase(File('${root.path}/main.db')));
    await startWriteGateRuntime(db, diag: (_) {});
    strip = buildStoryStrip(
      activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
      clock: () => now,
    );
  }

  /// The process ends.
  Future<void> stop() async {
    strip.dispose();
    WriteGateRuntime.resetForTest();
    await db.close();
    await HiveService.closeForTransfer();
    PersonalMetaOriginStore.debugReset();
    DeviceIdService.debugResetCacheForTesting();
  }

  setUp(() async {
    // The way a phone takes: no shortcut of a debug run on macOS.
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DeviceIdService.debugResetCacheForTesting();
    WriteGateRuntime.resetForTest();
    root = Directory.systemTemp.createTempSync('lifeos_thing_start_');
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
    ScopeService.setCurrentUserId(null);
    PersonalMetaOriginStore.debugReset();
    // The kinds of a switched build, in this test only.
    StoryStripSources.debugKinds = StoryKinds.forTest([
      ExpenseKind(),
      AssetKind(),
    ]);
    await start();
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await stop();
    StoryStripSources.debugKinds = null;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    root.deleteSync(recursive: true);
  });

  /// [text] sent in the chat, read as [kindId] ("Other reading" where the
  /// card shows another one first), then Save.
  Future<StripItem> tell(String text, String kindId, String id) async {
    await strip.add(
      proposeStory(
        StoryInput(
          inputId: id,
          text: text,
          ownerRef: 'guest',
          writtenAt: now,
          appLanguage: 'en',
          profileCurrency: 'USD',
        ),
        strip.kinds.all,
        now: now,
      ),
      ownerRef: 'guest',
    );
    final item = strip.items.singleWhere((i) => i.input.inputId == id);
    final at = item.alternatives.indexWhere((a) => a.proposal.kindId == kindId);
    if (at != item.shown) strip.switchAlternative(item.itemId, at);
    await strip.choose(item.itemId, ownerRefNow: 'guest');
    final saved = strip.item(item.itemId)!;
    expect(
      saved.state,
      StripItemState.saved,
      reason: '$text: ${saved.note} ${saved.refusal}',
    );
    return saved;
  }

  Future<String> fridge() async =>
      (await db.select(db.physicalAssets).get()).single.id;

  /// What the Records list of the fridge reads.
  Future<List<double>> records() async {
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    try {
      final sub = c.listen(
        assetDetailProvider(await fridge()).future,
        (_, _) {},
      );
      return [for (final e in (await sub.read())!.costs) e.amount];
    } finally {
      c.dispose();
    }
  }

  test('the cost stands at the fridge, also after a restart', () async {
    await tell('I bought a fridge', assetKindId, 'in-1');
    final cost = await tell(
      'I paid 40 USD to service the fridge',
      ExpenseKind.kindId,
      'in-2',
    );
    expect((cost.proposal as ExpenseProposal).entityRef?.id, await fridge());
    expect(await records(), [40.0]);
    expect(cost.linkLost, isFalse);
    await stop();
    await start();
    expect(await records(), [40.0]);
  });

  test('the box does not open at the save: the money is saved once and the '
      'item says that its link is not kept', () async {
    await tell('I bought a fridge', assetKindId, 'in-1');
    await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
    EncryptedBoxOpener.debugCipherProvider = () async =>
        throw StateError('the key is not readable now');
    final cost = await tell(
      'I paid 40 USD to service the fridge',
      ExpenseKind.kindId,
      'in-2',
    );
    expect(await db.select(db.financeTransactions).get(), hasLength(1));
    expect(cost.linkLost, isTrue);
    EncryptedBoxOpener.debugCipherProvider = null;
    expect(await records(), isEmpty, reason: 'no link is guessed later');
  });
}
