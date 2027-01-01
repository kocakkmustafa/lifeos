// L2-125: no key is kept on a phone before the recovery code was checked, and
// what an app start finds after a wrong code, a right code, a code left half
// way or an app that ended in the middle. The root gate, the recovery codes
// and the key service are the real ones; only the servers and the secure
// storage are in memory.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';

import '../../support/sync_recovery_phones.dart';

const _keyName = 'lifeos_sync_key_v1_$recoveryAccountId';

void main() {
  late RecoveryAccount account;
  late RecoveryPhone first;
  late RecoveryPhone second;

  setUp(() {
    account = RecoveryAccount();
    first = RecoveryPhone(account, 'phone-one-0001');
    second = RecoveryPhone(account, 'phone-two-0002');
  });

  tearDown(() => SyncKeyService.setStorage(const FlutterSecureStorage()));

  /// The first phone makes the first root with a confirmed code.
  Future<String> firstCode() async {
    final actions = first.start();
    final code = actions.makeCode()..confirmSeen();
    await actions.writeCode(code);
    return code.text;
  }

  test('a first code that was not typed back makes no root and keeps no key; '
      'after an app start a code is asked for again', () async {
    final actions = first.start();
    final code = actions.makeCode();
    await expectLater(
      actions.writeCode(code),
      throwsA(isA<SyncRecoveryCodeNotConfirmed>()),
    );
    expect(account.roots.claims, isEmpty);
    expect(account.wrappers.rows, isEmpty);
    expect(first.storage.data, isEmpty);

    final view = await first.start().look();
    expect(view.situation, SyncKeysSituation.noRootYet);
    expect(view.needsCode, isTrue);
    expect(first.storage.data, isEmpty);
  });

  test('a code left half way never opens anything later; the code written '
      'after the app start does', () async {
    final left = first.start().makeCode();
    final code = await firstCode();
    expect(code, isNot(left.text));

    final actions = second.start();
    await expectLater(
      actions.open(left.text),
      throwsA(isA<SyncRecoveryRejected>()),
    );
    expect(second.storage.data, isEmpty);
    expect(await actions.open(code), SyncKeysOpened.all);
  });

  test('a new code left half way leaves the code before it as the one that '
      'opens the data', () async {
    final code = await firstCode();
    final kept = Map.of(first.storage.data);
    final actions = first.start();
    for (final write in [actions.writeCode, actions.writeCodeAfterSeen]) {
      await expectLater(
        write(actions.makeCode()),
        throwsA(isA<SyncRecoveryCodeNotConfirmed>()),
      );
    }
    expect(account.roots.claims.keys, [1]);
    expect(account.wrappers.rows, hasLength(1));
    expect(first.storage.data, kept);

    final view = await first.start().look();
    expect(view.needsCode, isFalse);
    expect(await second.start().open(code), SyncKeysOpened.all);
  });

  test('a wrong code keeps nothing, also after an app start, and the right '
      'code still opens the data then', () async {
    final code = await firstCode();
    for (final wrong in [
      '',
      'not-a-code',
      code.substring(0, code.length - 1),
      SyncRecoveryCodes.makeForTest().text,
    ]) {
      await expectLater(
        second.start().open(wrong),
        throwsA(isA<SyncRecoveryRejected>()),
      );
      expect(second.storage.changes, 0, reason: 'nothing is even written');
      final view = await second.start().look();
      expect(view.situation, SyncKeysSituation.needsPairing);
      expect(second.storage.data, isEmpty);
    }

    expect(await second.start().open(code), SyncKeysOpened.all);
    expect(second.storage.data[_keyName], first.storage.data[_keyName]);
    final view = await second.start().look();
    expect(view.situation, SyncKeysSituation.holdsRoot);
    expect(view.needsCode, isFalse);
  });

  test(
    'the right code: the key is kept only after the account named it',
    () async {
      final code = await firstCode();
      final actions = second.start();
      final seen = <String>[];
      account.roots.after = (step) async {
        if (step == 'readClaim' && seen.isEmpty) {
          expect(second.storage.changes, 0);
          seen.add(step);
        }
      };
      await actions.open(code);
      expect(seen, ['readClaim']);
      expect(second.storage.data[_keyName], isNotNull);
    },
  );

  test('the app ends while a right code is being kept: the next start holds '
      'the checked key or none, and the code opens the data again', () async {
    final code = await firstCode();
    await second.start().open(code);
    final steps = second.storage.changes;
    expect(steps, greaterThan(2));

    for (var end = 1; end <= steps; end++) {
      final phone = RecoveryPhone(account, 'phone-cut-$end');
      final cut = phone.start();
      phone.storage.endsBefore = end;
      await expectLater(cut.open(code), throwsA(isA<AppEnded>()));

      final again = phone.start();
      final view = await again.look();
      final kept = phone.storage.data[_keyName];
      expect(
        view.situation,
        kept == null
            ? SyncKeysSituation.needsPairing
            : SyncKeysSituation.holdsRoot,
        reason: 'ended before change $end',
      );
      expect(await again.open(code), SyncKeysOpened.all);
      expect(phone.storage.data[_keyName], first.storage.data[_keyName]);
    }
  });

  group('a new code that is written while the clean-up of the older ones '
      'does not go through', () {
    for (final afterSeen in [false, true]) {
      test(afterSeen ? 'after a seen code' : 'a plain new code', () async {
        await firstCode();
        final actions = first.start();
        final code = actions.makeCode()..confirmSeen();
        var reads = 0;
        account.wrappers.before = (step) async {
          // The first look belongs to the write, the next one to the clean-up.
          if (step == 'deleteBelow' || (step == 'readNewest' && ++reads > 1)) {
            throw SyncServerRefused('503');
          }
        };
        await (afterSeen
            ? actions.writeCodeAfterSeen(code)
            : actions.writeCode(code));
        expect(account.wrappers.rows, hasLength(2));

        // The code is the account's: a later start asks for no other, the
        // code opens the data, and the clean-up is asked for again.
        account.wrappers.before = null;
        expect((await first.start().look()).needsCode, isFalse);
        expect(await second.start().open(code.text), SyncKeysOpened.all);
        first.start();
        await retireSupersededRecoveryWrappers(
          account.wrappers,
          const SecureSyncRecoveryCodeMarks(),
          recoveryAccountId,
        );
        expect(account.wrappers.cleaned, [2]);
      });
    }
  });

  test('neither the code nor the key is in a log line, an error or the '
      'storage under the code', () async {
    final said = StringBuffer();
    final before = debugPrint;
    debugPrint = (message, {wrapWidth}) => said.writeln(message);
    addTearDown(() => debugPrint = before);
    late String code;
    final wrong = SyncRecoveryCodes.makeForTest().text;
    await runZoned(
      () async {
        code = await firstCode();
        for (final typed in [wrong, code.substring(1), code]) {
          try {
            await second.start().open(typed);
          } catch (error, stack) {
            said.writeln('$error $stack');
          }
        }
      },
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => said.writeln(line),
      ),
    );
    final key = second.storage.data[_keyName]!;
    for (final secret in [code, wrong, code.replaceAll('-', ''), key]) {
      expect(said.toString().contains(secret), isFalse);
    }
    final kept = jsonEncode([first.storage.data, second.storage.data]);
    expect(kept.contains(code), isFalse);
    expect(kept.contains(code.replaceAll('-', '')), isFalse);
  });
}
