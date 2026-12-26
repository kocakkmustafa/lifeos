// Shared setup of the story binding tests: in-memory main database, a
// temporary encrypted Hive folder, mocked secure storage, and the REAL
// startWriteGateRuntime(db) so that the call lines of the runtime bind.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

const storyBindingOwnerA = 'acct:user-a';

class StoryBindingHarness {
  late Directory fixture;
  late AppDatabase db;
  final now = DateTime(2026, 12, 24, 21);

  Future<void> setUp() async {
    WriteGateRuntime.resetForTest();
    fixture = await Directory.systemTemp.createTemp('lifeos_story_bind_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    // The first start of the app makes the local data key; the gate only
    // reads it and refuses without one. The shortcut of a debug run on macOS
    // is off, so every machine takes the way a phone takes.
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    await PersonalMetaBox.store.open();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    // The real start: its call lines bind the ports under test.
    await startWriteGateRuntime(db, diag: (_) {});
  }

  Future<void> tearDown() async {
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    WriteGateRuntime.resetForTest();
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  }

  List<StripItem> items(
    StoryKinds kinds,
    String text, {
    String id = 'in-1',
    String? profileCurrency,
    String ownerRef = storyBindingOwnerA,
  }) => proposeStory(
    StoryInput(
      inputId: id,
      text: text,
      ownerRef: ownerRef,
      writtenAt: now,
      appLanguage: 'tr',
      profileCurrency: profileCurrency,
    ),
    kinds.all,
    now: now,
  );

  StoryCommit commit(StoryKinds kinds) => StoryCommit(
    kinds: kinds,
    activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
    isUndone: (j) async => (await db.select(db.writeJournals).get()).any(
      (r) => r.undoOf == j && r.status == 'applied',
    ),
    gate: () => JournaledWriters.current,
  );
}
