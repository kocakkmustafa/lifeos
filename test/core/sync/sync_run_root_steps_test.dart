// L2-124: the two quiet steps of a sync run around the root key (older keys
// before the pull, older recovery wrappers after the push). A failure of
// their own stops nothing; a run whose account is gone stops in them.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/core/sync/sync_run_root_steps.dart';

import '../../support/sync_root_versions_fakes.dart';

const _user = 'a1240000-0000-4000-8000-0000000000e1';

final class _RunEnded implements Exception {
  const _RunEnded();
}

/// A key store that fails at its first read, as a store or server may.
final class _FailingStore extends VersionedKeyStore {
  @override
  Future<int?> readActiveVersion(String userId) async =>
      throw const FormatException('read failed');
}

void main() {
  late bool ended;
  late int checks;

  void checkCurrent() {
    checks++;
    if (ended) throw const _RunEnded();
  }

  SyncRunRootSteps steps({Future<void> Function(String)? retire}) =>
      SyncRunRootSteps.parts(
        gate: () =>
            SyncRootGate(server: VersionedRootServer(), store: _FailingStore()),
        checkCurrent: checkCurrent,
        retire:
            retire ??
            (_) async => throw const FormatException('server refused'),
      );

  setUp(() {
    ended = false;
    checks = 0;
  });

  group('a failure of the step itself', () {
    test('before the pull: the run goes on', () async {
      await steps().fillOlderBeforePull(_user);
      expect(checks, 1, reason: 'the run is asked whether it is still current');
    });

    test('after the push: the run goes on', () async {
      await steps().retireOldRecoveryCodes(_user);
      expect(checks, 1, reason: 'the run is asked whether it is still current');
    });
  });

  group('the account of the run is gone meanwhile', () {
    test('before the pull: the run stops there', () async {
      ended = true;
      await expectLater(
        steps().fillOlderBeforePull(_user),
        throwsA(isA<_RunEnded>()),
      );
    });

    test('after the push: the run stops there', () async {
      ended = true;
      await expectLater(
        steps().retireOldRecoveryCodes(_user),
        throwsA(isA<_RunEnded>()),
      );
    });

    test('the end thrown from inside the step is not swallowed', () async {
      ended = true;
      await expectLater(
        steps(
          retire: (_) async {
            checkCurrent();
          },
        ).retireOldRecoveryCodes(_user),
        throwsA(isA<_RunEnded>()),
      );
    });
  });

  test('a step that went through asks nothing more', () async {
    await steps(retire: (_) async {}).retireOldRecoveryCodes(_user);
    expect(checks, 0);
  });
}
