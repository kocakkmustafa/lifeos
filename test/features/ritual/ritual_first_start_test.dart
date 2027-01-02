// L2-102 — the ritual and every other store of the personal box on a phone
// that has just been set up. The storage is opened by the app's own start
// (BootPreparation.run, the steps of the boot screen) and by nothing else: no
// test here opens a box by hand. Invented values only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/decisions/experiment.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/assistant/assistant_permission_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/decisions/experiment_store.dart';
import 'package:lifeos/data/decisions/weekly_goal_store.dart';
import 'package:lifeos/data/search/meaning_consent_store.dart';
import 'package:lifeos/data/story/correction_rule_memory.dart';
import 'package:lifeos/data/story/story_confirm_switch_store.dart';
import 'package:lifeos/data/story/story_origin_memory.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/features/ritual/ritual_providers.dart';
import 'package:lifeos/features/ritual/ritual_today_card.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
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
  const ledger = PersonalMetaRitualLedger();
  final morning = DateTime(2026, 12, 24, 9);

  /// The start of the app, as the boot screen runs it.
  Future<void> start() async {
    final prep = await BootPreparation.run(
      transferGate: () async => TransferGateOutcome.proceed,
      onTransferGateProceed: () {},
      isMounted: () => true,
      hydrateAppearance: () => true,
      hydrateLocale: () => true,
    );
    expect(prep.status, BootPreparationStatus.completed);
  }

  /// The process ends and the app is started again.
  Future<void> restart() async {
    await HiveService.closeForTransfer();
    PersonalMetaRitualLedger.debugReset();
    await start();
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
    root = Directory.systemTemp.createTempSync('lifeos_ritual_start_');
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
    ScopeService.setCurrentUserId(null);
    PersonalMetaRitualLedger.debugReset();
    PersonalMetaOriginStore.debugReset();
    debugRitualOn = true;
  });

  tearDown(() async {
    debugRitualOn = false;
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await HiveService.closeForTransfer();
    HiveEncryptionService.disableDevFallbackForTesting = false;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    root.deleteSync(recursive: true);
  });

  /// The slot due at [now] for the signed-in owner: the real ledger and the
  /// real reading of the areas in use.
  Future<RitualSlot?> dueAt(DateTime now) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        ritualClockProvider.overrideWithValue(() => now),
      ],
    );
    try {
      final sub = c.listen(ritualDueProvider, (_, _) {});
      final slot = await c.read(ritualDueProvider.future);
      sub.close();
      return slot;
    } finally {
      c.dispose();
      await db.close();
    }
  }

  test('a guest on a new phone has a morning and an evening due, also after '
      'a restart', () async {
    await start();
    for (final again in [false, true]) {
      if (again) await restart();
      expect(await dueAt(morning), RitualSlot.morning, reason: '$again');
      expect(
        await dueAt(DateTime(2026, 12, 24, 18)),
        RitualSlot.evening,
        reason: '$again',
      );
      expect(
        await dueAt(DateTime(2026, 12, 24, 23, 10)),
        RitualSlot.evening,
        reason: '$again',
      );
    }
  });

  test('the first choice of a new phone is kept, per owner, and outlives a '
      'restart', () async {
    await start();
    await ledger.setOff('guest', true);
    await restart();
    expect(await ledger.isOff('guest'), isTrue);
    expect(await dueAt(morning), isNull);

    ScopeService.setCurrentUserId('user-a');
    expect(await ledger.isOff('acct:user-a'), isFalse);
    expect(await dueAt(morning), RitualSlot.morning);
    await ledger.mark(
      'acct:user-a',
      morning,
      RitualSlot.morning,
      RitualDayStatus.skipped,
    );
    expect(await dueAt(morning), isNull);

    ScopeService.setCurrentUserId('user-b');
    expect(await dueAt(morning), RitualSlot.morning);
    ScopeService.setCurrentUserId(null);
    expect(await ledger.isOff('guest'), isTrue);
  });

  test('after an erase the phone is as new: nothing kept, and the next '
      'choice is kept again', () async {
    await start();
    await ledger.setOff('guest', true);
    await HiveService.clearAllUserData();
    PersonalMetaRitualLedger.debugReset();
    expect(await ledger.isOff('guest'), isFalse);
    expect(await dueAt(morning), RitualSlot.morning);
    expect(
      const AssistantPermissionStore().isOpen(),
      isTrue,
      reason: 'a store that only asks finds the box open, without a restart',
    );
    await ledger.setOff('guest', true);
    await restart();
    expect(await ledger.isOff('guest'), isTrue);
  });

  test('an erase also forgets a choice that could not be written', () async {
    await start();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        ritualClockProvider.overrideWithValue(() => morning),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    c.listen(ritualDueProvider, (_, _) {});
    // The reading opens stores: none of it may still run when the test ends,
    // or a store opens while the folder of this test is taken away.
    await c.read(ritualDueProvider.future);
    final broken = PersonalMetaRitualLedger(
      write: (data, {String? scope}) async => throw StateError('disk'),
    );
    await expectLater(broken.setOff('guest', true), throwsStateError);
    expect(await ledger.isOff('guest'), isTrue);
    await BackupLifecycle.wipe(HiveService.clearAllUserData);
    await c.read(ritualDueProvider.future);
    expect(await ledger.isOff('guest'), isFalse);
  });

  test(
    'a withdrawal and a stop are kept although the box had closed',
    () async {
      await start();
      const meaning = MeaningConsentStore();
      const experiments = ExperimentStore();
      const owner = 'user-a';
      await meaning.grant(scope: owner);
      await PersonalMetaBox.write({
        experimentsKey: {'started': true},
      }, scope: owner);
      await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
      await meaning.withdraw(scope: owner);
      expect(meaning.granted(scope: owner), isFalse);
      await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
      await experiments.stop(scope: owner);
      expect(PersonalMetaBox.read(scope: owner)[experimentsKey], isEmpty);
    },
  );

  test('every store of the personal box keeps its first value on a new '
      'phone', () async {
    await start();
    const guest = 'guest';

    const assistant = AssistantPermissionStore();
    expect(assistant.isOpen(), isTrue, reason: 'an intent is answered');
    await assistant.set(AssistantPermission.save, true, scope: guest);
    expect(assistant.allowed(AssistantPermission.save, scope: guest), isTrue);

    const confirm = StoryConfirmSwitchStore();
    await confirm.setAskFirst(guest, false);
    expect(await confirm.askFirst(guest), isFalse);

    const origins = PersonalMetaOriginStore();
    await origins.put(
      guest,
      'journal-1',
      const StoryOriginRef(
        story: 'two glasses of water',
        inputId: 'in-1',
        itemId: 'item-1',
        origin: RecordOrigin.said,
        start: 0,
        end: 20,
        kindId: 'water',
        recordId: 'rec-1',
      ),
    );
    expect((await origins.of(guest, 'journal-1'))?.story, contains('glasses'));

    const rules = PersonalMetaCorrectionRuleStore();
    await rules.remove(guest, 'no-such-rule');

    await const WeeklyGoalStore().choose(['sleep'], scope: guest);
    expect(const WeeklyGoalStore().chosen(scope: guest), ['sleep']);
    const plan = ExperimentPlan(
      condition: 'workout',
      outcome: 'sleep',
      startDay: 20261224,
    );
    await const ExperimentStore().start(plan, scope: guest);
    expect(const ExperimentStore().current(scope: guest), isNotNull);

    await const MeaningConsentStore().grant(scope: 'user-a');
    expect(const MeaningConsentStore().granted(scope: 'user-a'), isTrue);
  });

  group('the box is there but does not open', () {
    /// A start at which only the personal box fails to open.
    Future<void> startWithoutBox() async {
      await HiveService.closeForTransfer();
      PersonalMetaRitualLedger.debugReset();
      await start();
      await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
      EncryptedBoxOpener.debugCipherProvider = () async =>
          throw StateError('the key is not readable now');
    }

    void recover() => EncryptedBoxOpener.debugCipherProvider = null;

    test('the ledger says so, asks nothing, and reads again by itself '
        'once the box opens', () async {
      await start();
      await ledger.setOff('guest', true);
      await startWithoutBox();
      await expectLater(ledger.isOff('guest'), throwsStateError);
      await expectLater(ledger.setOff('guest', false), throwsStateError);
      expect(await dueAt(morning), isNull);

      recover();
      PersonalMetaRitualLedger.debugReset();
      expect(await ledger.isOff('guest'), isTrue, reason: 'not lost');
    });

    test('a value that could not be read is never replaced by one made '
        'without it', () async {
      await start();
      await const WeeklyGoalStore().choose(['sleep', 'mood'], scope: 'guest');
      await PersonalMetaBox.write({
        'okrCycles': {'c1': 'first'},
      });
      await startWithoutBox();
      expect(const WeeklyGoalStore().chosen(scope: 'guest'), isEmpty);
      recover();

      // Built on the empty reading of a moment ago.
      await expectLater(
        const WeeklyGoalStore().choose(['water'], scope: 'guest'),
        throwsStateError,
      );
      expect(const WeeklyGoalStore().chosen(scope: 'guest'), isNotEmpty);

      await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
      await expectLater(
        PersonalMetaBox.write({
          'okrCycles': {'c2': 'second'},
        }),
        throwsStateError,
      );
      expect(PersonalMetaBox.read()['okrCycles'], {'c1': 'first'});
      // Read again, the change goes through.
      await PersonalMetaBox.write({
        'okrCycles': {'c1': 'first', 'c2': 'second'},
      });
      expect(PersonalMetaBox.read()['okrCycles'], hasLength(2));
    });
  });

  group('the Settings row', () {
    Future<void> show(WidgetTester t, RitualLedger ledger) async {
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            ritualClockProvider.overrideWithValue(() => morning),
            ritualAreasProvider.overrideWith((ref) async => const {}),
            ritualLedgerProvider.overrideWithValue(ledger),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: RitualSettingsRow()),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    SwitchListTile row(WidgetTester t) => t.widget<SwitchListTile>(
      find.byKey(const ValueKey('ritual-settings-switch')),
    );

    testWidgets('an unreadable choice is not shown as on', (t) async {
      final l = _Memory()..readable = false;
      await show(t, l);
      expect(row(t).value, isFalse);
      expect(row(t).onChanged, isNull);
      expect(find.text('Could not read records'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('a tap is kept and shown', (t) async {
      final l = _Memory();
      await show(t, l);
      expect(row(t).value, isTrue);
      await t.tap(find.byKey(const ValueKey('ritual-settings-switch')));
      await t.pumpAndSettle();
      expect(l.off, isTrue);
      expect(row(t).value, isFalse);
      expect(find.byType(SnackBar), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });
  });
}

class _Memory implements RitualLedger {
  bool readable = true;
  bool off = false;

  @override
  Future<bool> isOff(String ownerRef) async =>
      readable ? off : throw StateError('not readable');
  @override
  Future<void> setOff(String ownerRef, bool v) async => off = v;
  @override
  Future<RitualDayStatus> status(String o, DateTime d, RitualSlot s) async =>
      RitualDayStatus.none;
  @override
  Future<Set<RitualQuestion>> answered(String o, DateTime d) async => {};
  @override
  Future<void> mark(
    String o,
    DateTime d,
    RitualSlot s,
    RitualDayStatus status,
  ) async {}
  @override
  Future<void> answer(String o, DateTime d, RitualQuestion q) async {}
}
