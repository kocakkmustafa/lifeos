// How the encrypted sync is turned on: by the keys screen of a build that has
// the sync, for the account signed in, once this phone holds the root of the
// account and a recovery code is written. Nothing else turns it on.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/sync_keys_binding.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_enabled_provider.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_flags.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';

import '../../support/sync_devices_fixture.dart';

const _t = '40000000-0000-4000-8000-000000000001';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;

  setUp(() async {
    f = SyncDevicesFixture();
    await f.start('phone-a');
    // As a phone that never synced.
    await HiveService.updateScopedMeta({
      'syncEnabled': false,
      'encryptedSyncEnabled': false,
    });
  });
  tearDown(() => f.stop());

  (Object?, Object?) flags() =>
      (f.meta['syncEnabled'], f.meta['encryptedSyncEnabled']);
  Future<SyncKeysActions> actions() async =>
      (await syncKeysActionsFor(SyncService.clientForTesting!))!;

  test('after the first recovery code, and not before; then the records go '
      'encrypted only', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await HiveService.writeTracker(
      _t,
      syncTracker(_t, at: now, device: 'phone-a', title: 'Private words'),
    );
    final steps = await actions();
    expect((await steps.lookAndStart()).needsCode, isTrue);
    expect(flags(), (false, false));
    await SyncService.syncNow();
    expect(f.server.rows, isEmpty);

    await steps.writeCode(steps.makeCode()..confirmSeen());
    expect(flags(), (false, false), reason: 'the screen looks again');
    final view = await steps.lookAndStart();
    expect(view.situation, SyncKeysSituation.holdsRoot);
    expect(view.isReady, isTrue);
    expect(flags(), (true, true));

    await SyncService.syncNow();
    expect(f.status, 'success');
    expect(f.server.rows, contains(_t));
    expect(f.server.tables['trackers'], isEmpty);
    expect(
      f.server.requests.where((r) => r.body.contains('Private words')),
      isEmpty,
    );
  });

  test('a build without the sync: no steps are offered and nothing is turned '
      'on, also with keys', () async {
    final steps = await actions();
    await steps.writeCode(steps.makeCode()..confirmSeen());
    SyncService.debugCloudSyncAvailableOverride = false;
    expect(syncKeysOffered, isFalse);
    expect((await steps.lookAndStart()).isReady, isTrue);
    expect(flags(), (false, false));
    SyncService.debugCloudSyncAvailableOverride = null;
    expect(syncKeysOffered, isFalse, reason: 'the switch is off by default');
    expect((await steps.lookAndStart()).isReady, isTrue);
    expect(flags(), (false, false));
    SyncService.debugCloudSyncAvailableOverride = true;
    expect(syncKeysOffered, isTrue);
  });

  test('the screen is told that the sync starts there only while it can: not '
      'when it is on, and not in a build without it', () async {
    final steps = await actions();
    expect((await steps.look()).startsSync, isTrue);
    SyncService.debugCloudSyncAvailableOverride = false;
    expect((await steps.look()).startsSync, isFalse);
    SyncService.debugCloudSyncAvailableOverride = true;
    await steps.writeCode(steps.makeCode()..confirmSeen());
    await steps.lookAndStart();
    expect((await steps.look()).startsSync, isFalse);
  });

  test('a phone that does not hold the root of the account is not turned '
      'on', () async {
    final steps = await actions();
    await steps.writeCode(steps.makeCode()..confirmSeen());
    await f.use('phone-b', withKey: false);
    await HiveService.updateScopedMeta({
      'syncEnabled': false,
      'encryptedSyncEnabled': false,
    });
    final view = await (await actions()).lookAndStart();
    expect(view.situation, SyncKeysSituation.needsPairing);
    expect(view.isReady, isFalse);
    expect(flags(), (false, false));
  });

  test('without an account of a person (an anonymous session) nothing is '
      'turned on', () async {
    await f.stop();
    f = SyncDevicesFixture();
    await f.start('phone-a', anonymous: true);
    await HiveService.updateScopedMeta({
      'syncEnabled': false,
      'encryptedSyncEnabled': false,
    });
    final steps = await actions();
    expect((await steps.look()).startsSync, isFalse);
    await steps.writeCode(steps.makeCode()..confirmSeen());
    expect((await steps.lookAndStart()).isReady, isTrue);
    expect(flags(), (false, false));
  });

  test('another account or an erase in between: nothing is turned on for '
      'anybody', () async {
    final steps = await actions();
    await steps.writeCode(steps.makeCode()..confirmSeen());
    ScopeService.setCurrentUserId('somebody-else');
    await expectLater(
      steps.lookAndStart(),
      throwsA(isA<BackupOperationCancelled>()),
    );
    expect(EncryptedSyncFlags.isEnabled, isFalse);
    expect(f.meta['syncEnabled'], isNot(true));
    ScopeService.setCurrentUserId(SyncDevicesFixture.account);
    expect(flags(), (false, false));
  });

  test('a choice made before stays: what is on is not written again', () async {
    final steps = await actions();
    await steps.writeCode(steps.makeCode()..confirmSeen());
    await steps.lookAndStart();
    await SyncService.setEnabled(false);
    await steps.lookAndStart();
    expect(flags(), (false, true));
  });

  test('no write shows the sync on without the encrypted path', () async {
    final steps = await actions();
    await steps.writeCode(steps.makeCode()..confirmSeen());
    final seen = <(Object?, Object?)>[];
    final sub = Hive.box<Map>(
      'app_meta',
    ).watch().listen((_) => seen.add(flags()));
    await steps.lookAndStart();
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, isNotEmpty);
    expect(seen, everyElement((true, true)));
  });

  test('the switch in the app shows it at once', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(syncEnabledProvider), isFalse);
    final steps = (await syncKeysActionsFor(
      SyncService.clientForTesting!,
      onSwitched: () => c.invalidate(syncEnabledProvider),
    ))!;
    await steps.writeCode(steps.makeCode()..confirmSeen());
    await steps.lookAndStart();
    expect(c.read(syncEnabledProvider), isTrue);
  });
}
