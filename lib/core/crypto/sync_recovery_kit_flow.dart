import 'package:cryptography/cryptography.dart';

import 'package:lifeos/core/crypto/human_code.dart';
import 'package:lifeos/core/crypto/sync_recovery_kit.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';

enum SyncRecoveryKitOutcomeKind {
  /// Kod doğru: A'nın mevcut kökü çözüldü.
  recovered,

  /// Kod verilmedi: ikinci cihaz yeni kök ÜRETMEZ, ret.
  codeRequired,

  /// Kod biçimi/sağlaması bozuk (yerelde elendi; sunucuya gitmez).
  codeInvalid,

  /// Biçim geçerli ama bu sarmalayıcıyı açmıyor (yanlış kod ya da bağlam).
  codeRejected,
}

final class SyncRecoveryKitOutcome {
  const SyncRecoveryKitOutcome._(this.kind, this.rootKey);

  const SyncRecoveryKitOutcome.recovered(SecretKey rootKey)
    : this._(SyncRecoveryKitOutcomeKind.recovered, rootKey);
  const SyncRecoveryKitOutcome.rejected(SyncRecoveryKitOutcomeKind kind)
    : this._(kind, null);

  final SyncRecoveryKitOutcomeKind kind;

  /// Yalnız [SyncRecoveryKitOutcomeKind.recovered] iken dolu. Başka hiçbir
  /// durumda kök anahtar yoktur ve bu akış hiçbir zaman yeni kök üretmez.
  final SecretKey? rootKey;

  bool get isRecovered => kind == SyncRecoveryKitOutcomeKind.recovered;

  @override
  String toString() => 'SyncRecoveryKitOutcome(${kind.name}, <redacted>)';
}

/// Kurtarma kiti akışının saf çekirdeği (ağ, depolama, UI yok).
///
/// Cihaz A mevcut kökü RK1 koduyla sarar; cihaz B yalnız kodla çözer. Kod
/// yoksa B'nin önünde "yeni kök üret" yolu bulunmaz: sonuç açık bir ret.
final class SyncRecoveryKitFlow {
  SyncRecoveryKitFlow({SyncRecoveryProtocol? protocol})
    : _protocol = protocol ?? SyncRecoveryProtocol();

  final SyncRecoveryProtocol _protocol;

  /// Cihaz A: mevcut kökü, RK1 kodunun baytlarıyla sarar.
  Future<SyncRecoveryWrapper> wrapForCode({
    required SecretKey rootKey,
    required List<int> codeBytes,
    required SyncRecoveryContext context,
    required DateTime now,
  }) async {
    final kit = await SyncRecoveryKit.fromHumanCodeBytes(codeBytes);
    return _protocol.wrapRootKey(
      rootKey: rootKey,
      proof: SyncRecoveryProof.offlineKit(kit),
      context: context,
      now: now,
    );
  }

  /// Cihaz B: kodla A'nın mevcut kökünü çözer. Kod yoksa ya da yanlışsa kök
  /// yoktur; hiçbir koşulda yeni kök üretilmez.
  Future<SyncRecoveryKitOutcome> recoverOnSecondDevice({
    required SyncRecoveryWrapper wrapper,
    required String? codeInput,
    required SyncRecoveryContext expectedContext,
    required DateTime now,
  }) async {
    if (codeInput == null || codeInput.trim().isEmpty) {
      return const SyncRecoveryKitOutcome.rejected(
        SyncRecoveryKitOutcomeKind.codeRequired,
      );
    }
    final bytes = RecoveryCode.parse(codeInput);
    if (bytes == null) {
      return const SyncRecoveryKitOutcome.rejected(
        SyncRecoveryKitOutcomeKind.codeInvalid,
      );
    }
    try {
      final kit = await SyncRecoveryKit.fromHumanCodeBytes(bytes);
      final root = await _protocol.unwrapRootKey(
        wrapper: wrapper,
        proof: SyncRecoveryProof.offlineKit(kit),
        expectedContext: expectedContext,
        now: now,
      );
      return SyncRecoveryKitOutcome.recovered(root);
    } on SyncRecoveryRejected {
      return const SyncRecoveryKitOutcome.rejected(
        SyncRecoveryKitOutcomeKind.codeRejected,
      );
    } on SyncRecoveryKitInvalid {
      return const SyncRecoveryKitOutcome.rejected(
        SyncRecoveryKitOutcomeKind.codeRejected,
      );
    }
  }
}
