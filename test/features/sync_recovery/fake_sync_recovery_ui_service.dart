import 'dart:async';
import 'dart:math';

import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_ui_contract.dart';

const _crockford = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// İnsan Kodu v1'in YAPISINI taklit eder (`RK1-` + 8 grup × 4 Crockford
/// simgesi); sağlama toplamı hesaplanmaz (o Arka Uç'un ayrıştırıcısıdır).
String _fakeHumanCode(Random random) {
  final groups = List.generate(
    8,
    (_) => List.generate(4, (_) => _crockford[random.nextInt(32)]).join(),
  );
  return 'RK1-${groups.join('-')}';
}

String _plain(String code) =>
    code.replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();

/// LIFE-197 testleri için SAHTE servis: gerçek servis (LIFE-186, Arka Uç) yok.
/// Sunucu, ağ, anahtar saklama ve gerçek ayrıştırma taklit edilir. "Kod
/// doğrulanmadan eşitleme açılmaz" kapısı burada da gerçek kapıyla aynı
/// davranır ([enableEncryptedSync] doğrulanmamışsa `false`); asıl kapı Arka Uç
/// testlerindedir.
class FakeSyncRecoveryUiService implements SyncRecoveryUiService {
  FakeSyncRecoveryUiService({
    this.choice,
    this.restoreResult = RecoveryRestoreResult.restored,
    this.pairingResult = PairingResult.paired,
    this.approveResult = PairingApproveResult.approved,
    this.setupThrows = false,
    this.pairingStartThrows = false,
    DateTime? pairingExpiresAt,
  }) : pairingExpiresAt = pairingExpiresAt ?? DateTime(2026, 12, 3, 18, 30);

  SyncChoice? choice;
  RecoveryRestoreResult restoreResult;
  PairingResult pairingResult;
  PairingApproveResult approveResult;
  bool setupThrows;
  bool pairingStartThrows;

  /// İstisna fırlatılacak çağrılar: current, choose, verify, enable, restore,
  /// await, approve. İstisna iletisi kasıtlı olarak kodu İÇERİR (sızma denemesi).
  final Set<String> throwsOn = {};

  void _maybeThrow(String name) {
    if (throwsOn.contains(name)) {
      throw StateError('boom ${shownCode ?? ""}');
    }
  }
  final DateTime pairingExpiresAt;

  /// Kullanıcının beklemesini sürdürmek için: tamamlanana dek [awaitPairing]
  /// yanıt vermez.
  Completer<PairingResult>? pairingGate;

  String? shownCode;
  bool verified = false;
  bool syncEnabled = false;
  bool localOnlyChosen = false;
  int begins = 0;
  int pairingStarts = 0;
  final List<String> restoreAttempts = [];
  final List<String> approveAttempts = [];

  @override
  Future<SyncChoice?> currentChoice() async {
    _maybeThrow('current');
    return syncEnabled ? SyncChoice.encrypted : choice;
  }

  @override
  Future<void> chooseLocalOnly() async {
    _maybeThrow('choose');
    localOnlyChosen = true;
    choice = SyncChoice.localOnly;
  }

  @override
  Future<String> beginRecoveryCodeSetup() async {
    begins++;
    if (setupThrows) throw StateError('unavailable');
    verified = false;
    return shownCode = _fakeHumanCode(Random.secure());
  }

  /// Sahte ayrıştırma: önek + 56 simge; gerçeği Arka Uç yapar.
  static bool looksLikeHumanCode(String code) =>
      RegExp(r'^RK1[0-9A-HJKMNP-TV-Z]{32}$').hasMatch(_plain(code));

  @override
  Future<RecoveryVerifyResult> verifyRecoveryCode(String enteredCode) async {
    _maybeThrow('verify');
    if (!looksLikeHumanCode(enteredCode)) {
      return RecoveryVerifyResult.formatInvalid;
    }
    if (_plain(enteredCode) != _plain(shownCode!)) {
      return RecoveryVerifyResult.mismatch;
    }
    verified = true;
    return RecoveryVerifyResult.verified;
  }

  @override
  Future<bool> enableEncryptedSync() async {
    _maybeThrow('enable');
    if (!verified) return false;
    syncEnabled = true;
    return true;
  }

  @override
  Future<RecoveryRestoreResult> restoreWithRecoveryCode(
    String enteredCode,
  ) async {
    restoreAttempts.add(enteredCode);
    _maybeThrow('restore');
    return restoreResult;
  }

  @override
  Future<PairingOffer> startPairingAsNewDevice() async {
    pairingStarts++;
    if (pairingStartThrows) throw StateError('unavailable');
    return PairingOffer(
      displayCode: 'K7Q2-9XMD',
      expiresAt: pairingExpiresAt,
    );
  }

  @override
  Future<PairingResult> awaitPairing(PairingOffer offer) {
    if (throwsOn.contains('await')) return Future.error(StateError('boom'));
    final gate = pairingGate;
    if (gate != null) return gate.future;
    return Future.value(pairingResult);
  }

  @override
  Future<PairingApproveResult> approvePairing(String displayCode) async {
    approveAttempts.add(displayCode);
    _maybeThrow('approve');
    return approveResult;
  }
}
