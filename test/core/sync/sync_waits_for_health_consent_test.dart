// L2-173: records leave the device only once the server has the health consent
// given here; a person who never gave it syncs everything as before.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/domain/consent/consent.dart';

import '../../helpers/consent_fixtures.dart';
import '../../support/sync_devices_fixture.dart';

class _Record implements ConsentDecisions {
  bool refuses = true;
  @override
  Future<void> record(
    List<Map<String, Object>> decisions, {
    required String account,
  }) async {
    if (refuses) throw const ConsentRemoteFailure('refused');
  }
}

String _id(int n) => '10000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const a = SyncDevicesFixture.account;
  late SyncDevicesFixture f;
  late _Record record;
  late ConsentService consents;

  setUp(() async {
    resetConsentProcessState();
    ConsentService.debugResetQueues();
    f = SyncDevicesFixture();
    await f.start('phone-a');
    record = _Record();
    consents = ConsentService(
      store: const SecureSettingsConsentStore(),
      remote: const DisabledConsentRemote(),
      effects: const NoConsentEffects(),
      decisions: record,
      accountId: () => a,
      onSnapshot: (_) {},
    );
  });
  tearDown(() async {
    consents.dispose();
    ConsentService.debugResetQueues();
    await f.stop();
    resetConsentProcessState();
  });

  Future<void> tracker(int n) => HiveService.writeTracker(
    _id(n),
    syncTracker(
      _id(n),
      at: DateTime.now().millisecondsSinceEpoch - 60000,
      device: f.device,
    ),
  );
  Future<ConsentResult> allow() =>
      consents.grant(ConsentPurpose.health, source: 'test', reportLater: true);

  test('never asked, or said no: everything syncs', () async {
    await tracker(1);
    await SyncService.syncNow();
    expect(f.server.rows.keys, [_id(1)]);

    await consents.withdraw(ConsentPurpose.health, source: 'test');
    await tracker(2);
    await SyncService.syncNow();
    expect(f.server.rows.keys, [_id(1), _id(2)]);
  });

  test('a consent that waits for the server holds the run; it goes on once '
      'the server has it, and after a restart only then', () async {
    expect((await allow()).outcome, ConsentOutcome.done);
    await tracker(1);
    await SyncService.syncNow(manual: true);
    expect(await SyncService.resync(), isNull);
    expect(f.server.requests, isEmpty);

    record.refuses = false;
    expect(await consents.sendDecisions(), isTrue);
    await SyncService.syncNow();
    expect(f.server.rows.keys, [_id(1)]);

    ConsentService.debugResetQueues(); // a new process
    await tracker(2);
    await SyncService.syncNow();
    expect(f.server.rows.keys, [_id(1)]);
    await consents.retryPending();
    await SyncService.syncNow();
    expect(f.server.rows.keys, [_id(1), _id(2)]);
  });

  test('a consent given while a run is on its way stops the run before it '
      'sends', () async {
    await tracker(1);
    f.server.answer = (r) async {
      if (r.method == 'GET' && r.url.path.endsWith(kEncryptedSyncTable)) {
        f.server.answer = null;
        await allow();
      }
      return null;
    };
    await SyncService.syncNow();
    expect(f.server.answer, isNull, reason: 'the run was on its way');
    expect(f.server.requests.where((r) => r.method != 'GET'), isEmpty);
  });
}
