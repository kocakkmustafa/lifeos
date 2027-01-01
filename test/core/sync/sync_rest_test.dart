// The person turns the encrypted sync off on this phone and on again, with the
// steps of the keys screen: while it rests no record leaves or arrives, and
// afterwards it goes on from where it was. One server in memory; no evidence
// about a real one. Invented data.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/sync_keys_binding.dart';
import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/sync_enabled_provider.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/sync_devices_fixture.dart';

String _id(int n) => '50000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';
final _t = _id(1), _edited = _id(2), _deleted = _id(3), _other = _id(4);

const _person = AuthUser(
  id: SyncDevicesFixture.account,
  email: 'person@example.invalid',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  late int now;

  setUp(() async {
    now = DateTime.now().millisecondsSinceEpoch;
    f = SyncDevicesFixture();
    await f.start('phone-a');
  });
  tearDown(() => f.stop());

  int ago(Duration d) => now - d.inMilliseconds;
  int justNow() => DateTime.now().millisecondsSinceEpoch + 1;

  Future<SyncKeysActions> actions({void Function()? onSwitched}) async =>
      (await syncKeysActionsFor(
        SyncService.clientForTesting!,
        onSwitched: onSwitched,
      ))!;
  Future<void> rest(bool rest) async => (await actions()).setResting!(rest);

  Future<void> entry(String id, int at, String note, {bool gone = false}) =>
      HiveService.writeTrackerEntry(id, {
        ...syncEntry(id, at: at, device: f.device, tracker: _t, note: note),
        'isDeleted': gone,
      }, pendingSync: true);
  String? note(String id) => HiveService.readEntry(id)?['note'] as String?;
  bool gone(String id) =>
      HiveService.readEntry(id) == null ||
      HiveService.readEntry(id)!['isDeleted'] == true;

  /// Runs until the sync has come to rest, as the regular timer would.
  Future<void> settle() async {
    for (var i = 0; i < 2; i++) {
      await SyncService.syncNow();
      expect(f.status, 'success');
    }
  }

  /// Three records that phone A and phone B both have.
  Future<void> bothHaveThem() async {
    final at = ago(const Duration(minutes: 9));
    await HiveService.writeTracker(_t, syncTracker(_t, at: at, device: 'a'));
    for (final id in [_edited, _deleted, _other]) {
      await entry(id, at, 'First');
    }
    await settle();
    await f.use('phone-b');
    await settle();
    expect(note(_edited), 'First');
    await f.use('phone-a');
  }

  /// As if the last complete run of this phone was [away] ago.
  Future<void> lastRunWas(Duration away) => HiveService.updateScopedMeta({
    'lastSyncAtEpochMs': ago(away),
    kSyncRunAtMetaKey: ago(away),
    'syncSentVersions': {
      ...f.meta['syncSentVersions'] as Map,
      'runAt': ago(away),
    },
  });

  test('only the own switch of the person changes; keys, code, path and the '
      'place of the last run stay, and looking at the screen changes '
      'nothing', () async {
    await bothHaveThem();
    final steps = await actions();
    await steps.writeCode(steps.makeCode()..confirmSeen());
    await steps.lookAndStart();
    final before = f.meta;
    expect(steps.runState!(), SyncKeysRun.on);
    expect(syncKeysRowFor(_person), SyncKeysRow.keys);

    await steps.setResting!(true);
    expect(f.meta, {...before, 'syncEnabled': false});
    expect(steps.runState!(), SyncKeysRun.rests);
    expect(syncKeysRowFor(_person), SyncKeysRow.rests);

    for (var i = 0; i < 2; i++) {
      final view = await (await actions()).lookAndStart();
      expect(view.isReady, isTrue);
      expect(view.saysStart, isFalse);
    }
    expect(f.meta['syncEnabled'], isFalse);

    await steps.setResting!(false);
    expect(f.meta['syncEnabled'], isTrue);
    expect(steps.runState!(), SyncKeysRun.on);
  });

  test('while it rests nothing is asked or sent: a local write, a run by hand, '
      'the start of the app, its regular runs, a new sign-in', () async {
    await bothHaveThem();
    await rest(true);
    SharedPreferences.setMockInitialValues({});
    SupabaseConfig.debugOverride = (
      url: 'https://rest.invalid',
      key: 'publishable',
    );
    SyncService.setInterval(const Duration(milliseconds: 10));
    addTearDown(() async {
      SyncService.stopBackground();
      SyncService.setInterval(const Duration(minutes: 1));
      await SupabaseService.debugReset();
      SupabaseConfig.debugOverride = null;
    });
    Future<void> wait() =>
        Future<void>.delayed(const Duration(milliseconds: 120));

    f.server.requests.clear();
    await entry(_edited, justNow(), 'Meanwhile');
    await SyncService.scheduleSync(delay: Duration.zero);
    await SyncService.syncNow(manual: true);
    expect(await SyncService.resync(), isNull);
    await wait();
    expect(f.server.requests, isEmpty);

    await f.use('phone-a');
    expect(f.meta['syncEnabled'], isFalse, reason: 'kept over a restart');
    await SyncService.startBackground();
    await wait();
    final session = SyncService.clientForTesting!.auth.currentSession!;
    final signedIn = SupabaseService.client.auth.onAuthStateChange.firstWhere(
      (state) => state.session != null,
    );
    await SupabaseService.client.auth.recoverSession(
      jsonEncode(session.toJson()),
    );
    await signedIn;
    await wait();
    expect(f.server.requests, isEmpty);

    // The same app, the same sign-in: on again, the regular runs begin.
    await rest(false);
    final clock = Stopwatch()..start();
    while ((await f.payloadOf(_edited))['note'] != 'Meanwhile') {
      if (clock.elapsed > const Duration(seconds: 10)) fail('not sent');
      await wait();
    }
    f.server.requests.clear();
    await wait();
    expect(f.server.requests, isNotEmpty, reason: 'the regular runs');

    // Off while the regular runs go on: the one under way may end its request.
    await rest(true);
    await wait();
    f.server.requests.clear();
    await wait();
    expect(f.server.requests, isEmpty);
  });

  for (final away in const [Duration(minutes: 5), Duration(days: 40)]) {
    test(
      'what is changed and deleted meanwhile, here and elsewhere, arrives on '
      'both phones after a rest of ${away.inMinutes} minutes',
      () async {
        await bothHaveThem();
        await lastRunWas(away);
        await rest(true);
        await entry(_edited, justNow(), 'Edited here');
        await entry(_deleted, justNow(), 'First', gone: true);

        await f.use('phone-b');
        await entry(_other, justNow(), 'First', gone: true);
        await settle();
        expect(note(_edited), 'First', reason: 'phone A sends nothing');
        expect(gone(_deleted), isFalse);

        await f.use('phone-a');
        await SyncService.syncNow();
        expect(gone(_other), isFalse, reason: 'phone A receives nothing');
        await rest(false);
        await settle();
        await f.use('phone-b');
        await settle();
        for (final phone in ['phone-b', 'phone-a']) {
          await f.use(phone);
          await settle();
          expect(note(_edited), 'Edited here', reason: phone);
          expect(gone(_deleted), isTrue, reason: phone);
          expect(gone(_other), isTrue, reason: phone);
        }
        expect((await f.payloadOf(_deleted))['isDeleted'], isTrue);
        expect((await f.payloadOf(_other))['isDeleted'], isTrue);
      },
    );
  }

  test('a record the server has forgotten during a long rest is held, not '
      'sent again', () async {
    final old = ago(const Duration(days: 60));
    await HiveService.writeTracker(_t, syncTracker(_t, at: old, device: 'a'));
    await entry(_other, old, 'Old');
    await settle();
    await lastRunWas(const Duration(days: 40));
    await rest(true);
    f.server.rows.remove(_other);
    await rest(false);
    await SyncService.syncNow();
    expect(f.server.rows, isNot(contains(_other)));
    expect(SyncService.heldResurrectionCount, 1);
  });

  test('turned off during a run, at each of its requests: no request follows, '
      'nothing counts as done, and afterwards it goes on and ends '
      'whole', () async {
    var cuts = 0;
    for (var at = 0; ; at++) {
      if (at > 0) {
        await f.stop();
        f = SyncDevicesFixture();
        await f.start('phone-a');
      }
      await bothHaveThem();
      await f.use('phone-b');
      await entry(_other, justNow(), 'Edited there');
      await settle();
      await f.use('phone-a');
      await entry(_edited, justNow(), 'Edited here');
      final steps = await actions();
      final place = f.meta['lastSyncAtEpochMs'],
          ranAt = f.meta[kSyncRunAtMetaKey];

      var asked = 0;
      f.server.requests.clear();
      f.server.answer = (_) async {
        if (asked++ == at) await steps.setResting!(true);
        return null;
      };
      await SyncService.syncNow();
      f.server.answer = null;
      if (asked <= at) break; // the run has no more requests
      cuts++;
      expect(f.server.requests, hasLength(at + 1), reason: 'request $at');
      expect(f.status, 'idle', reason: 'request $at');
      expect(f.meta['lastSyncAtEpochMs'], place, reason: 'request $at');
      expect(f.meta[kSyncRunAtMetaKey], ranAt, reason: 'request $at');
      expect(f.meta['syncEnabled'], isFalse, reason: 'request $at');

      await rest(false);
      await settle();
      expect(note(_edited), 'Edited here');
      expect(note(_other), 'Edited there');
      expect((await f.payloadOf(_edited))['note'], 'Edited here');
      expect((await f.payloadOf(_other))['note'], 'Edited there');
      expect(HiveService.readEntry(_edited)!['localSyncPending'], isNot(true));
    }
    expect(cuts, greaterThan(5));
  });

  test('the choice belongs to one account: another one on this phone keeps '
      'its own, and nothing is switched after the account changed', () async {
    final steps = await actions();
    ScopeService.setCurrentUserId('somebody-else');
    await HiveService.updateScopedMeta({
      'syncEnabled': true,
      'encryptedSyncEnabled': true,
    });
    final theirs = f.meta;
    await expectLater(
      steps.setResting!(true),
      throwsA(isA<BackupOperationCancelled>()),
    );
    expect(f.meta, theirs);
    ScopeService.setCurrentUserId(SyncDevicesFixture.account);
    expect(f.meta['syncEnabled'], isTrue);

    await rest(true);
    ScopeService.setCurrentUserId('somebody-else');
    expect(f.meta, theirs);
    ScopeService.setCurrentUserId(SyncDevicesFixture.account);
    expect(f.meta['syncEnabled'], isFalse, reason: 'after coming back');
  });

  test('before the sync was set up, in a build without it and for an anonymous '
      'session there is nothing to turn off or on', () async {
    Future<void> nothing() async {
      final before = f.meta, steps = await actions();
      expect(steps.runState!(), SyncKeysRun.notYet);
      await steps.setResting!(true);
      await steps.setResting!(false);
      expect(f.meta, before);
    }

    SyncService.debugCloudSyncAvailableOverride = false;
    await nothing();
    SyncService.debugCloudSyncAvailableOverride = true;
    await HiveService.updateScopedMeta({
      'syncEnabled': false,
      'encryptedSyncEnabled': false,
    });
    await nothing();
    await f.stop();
    f = SyncDevicesFixture();
    await f.start('phone-a', anonymous: true);
    await nothing();
  });

  test('the switch in the app shows it at once', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(syncEnabledProvider), isTrue);
    final steps = await actions(
      onSwitched: () => c.invalidate(syncEnabledProvider),
    );
    await steps.setResting!(true);
    expect(c.read(syncEnabledProvider), isFalse);
    await steps.setResting!(false);
    expect(c.read(syncEnabledProvider), isTrue);
  });

  // The steps are the only way: no other place of the app turns it on or off.
  test('no other code of the app uses the switch', () {
    final callers = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where(
          (file) => file.readAsStringSync().contains('SyncService.setEnabled('),
        )
        .map((file) => file.path);
    expect(callers, ['lib/app/di/sync_keys_binding.dart']);
  });
}
