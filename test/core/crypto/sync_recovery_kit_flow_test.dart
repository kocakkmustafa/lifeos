import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/human_code.dart';
import 'package:lifeos/core/crypto/sync_recovery_kit_flow.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';
import 'package:lifeos/core/sync/sync_recovery_state_machine.dart';

// LIFE-186: kurtarma kiti akışı. Cihaz/ağ yok; saf çekirdek.
void main() {
  final now = DateTime.utc(2026, 12, 14, 12);
  SyncRecoveryContext context() => SyncRecoveryContext(
    accountBinding: 'account-a',
    sourceDeviceId: 'device-a',
    recipientDeviceId: 'device-b',
    generation: 3,
    keyVersion: 1,
    sessionId: 'session-1',
    recipientPublicKeyDigest: 'digest-b',
    expiresAt: now.add(const Duration(minutes: 5)),
  );
  final codeBytes = Uint8List.fromList(List<int>.generate(16, (i) => i + 1));
  final otherBytes = Uint8List.fromList(List<int>.generate(16, (i) => 90 - i));

  Future<(SecretKey, SyncRecoveryWrapper)> deviceA() async {
    final root = SecretKeyData.random(length: 32);
    final wrapper = await SyncRecoveryKitFlow().wrapForCode(
      rootKey: root,
      codeBytes: codeBytes,
      context: context(),
      now: now,
    );
    return (root, wrapper);
  }

  test('B kodsuz -> yeni kök yok', () async {
    final (_, wrapper) = await deviceA();
    for (final missing in <String?>[null, '', '  \n ']) {
      final outcome = await SyncRecoveryKitFlow().recoverOnSecondDevice(
        wrapper: wrapper,
        codeInput: missing,
        expectedContext: context(),
        now: now,
      );
      expect(outcome.kind, SyncRecoveryKitOutcomeKind.codeRequired);
      expect(outcome.rootKey, isNull);
      expect(outcome.isRecovered, isFalse);
    }
    // B'nin durum makinesi de kodsuz yazmaya geçmez.
    final machine = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: false,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
    );
    expect(machine.state, SyncRecoveryState.recoveryRequired);
    expect(machine.canWriteEncryptedState, isFalse);
  });

  test("B doğru kod -> A'nın kökünün aynısı", () async {
    final (root, wrapper) = await deviceA();
    final typed = RecoveryCode.encode(codeBytes).toLowerCase();
    final outcome = await SyncRecoveryKitFlow().recoverOnSecondDevice(
      wrapper: wrapper,
      codeInput: typed,
      expectedContext: context(),
      now: now,
    );
    expect(outcome.kind, SyncRecoveryKitOutcomeKind.recovered);
    expect(await outcome.rootKey!.extractBytes(), await root.extractBytes());
  });

  test('B yanlış/bozuk kod -> ret, kök yok', () async {
    final (_, wrapper) = await deviceA();
    final good = RecoveryCode.encode(codeBytes);
    final wrongButValid = RecoveryCode.encode(otherBytes);
    final corrupted = '${good.substring(0, good.length - 1)}Y';
    final cases = <String, SyncRecoveryKitOutcomeKind>{
      wrongButValid: SyncRecoveryKitOutcomeKind.codeRejected,
      corrupted: SyncRecoveryKitOutcomeKind.codeInvalid,
      'TC1-${good.substring(4)}': SyncRecoveryKitOutcomeKind.codeInvalid,
    };
    for (final entry in cases.entries) {
      final outcome = await SyncRecoveryKitFlow().recoverOnSecondDevice(
        wrapper: wrapper,
        codeInput: entry.key,
        expectedContext: context(),
        now: now,
      );
      expect(outcome.kind, entry.value, reason: entry.key);
      expect(outcome.rootKey, isNull);
    }
  });

  test('doğru kod ama süresi dolmuş/bağlam farklı -> ret', () async {
    final (_, wrapper) = await deviceA();
    final good = RecoveryCode.encode(codeBytes);
    final expired = await SyncRecoveryKitFlow().recoverOnSecondDevice(
      wrapper: wrapper,
      codeInput: good,
      expectedContext: context(),
      now: now.add(const Duration(minutes: 6)),
    );
    expect(expired.kind, SyncRecoveryKitOutcomeKind.codeRejected);
    final otherCtx = await SyncRecoveryKitFlow().recoverOnSecondDevice(
      wrapper: wrapper,
      codeInput: good,
      expectedContext: context().copyWith(generation: 4),
      now: now,
    );
    expect(otherCtx.kind, SyncRecoveryKitOutcomeKind.codeRejected);
    expect(otherCtx.rootKey, isNull);
  });
}
