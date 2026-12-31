import 'dart:convert';

import 'package:lifeos/core/privacy/consent_process_memory.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/domain/consent/consent.dart';

/// One decision as the server's record takes it.
Map<String, Object> consentDecisionWire(ConsentEntry e) => {
  'purpose': e.purpose.wire,
  'granted': e.granted,
  'textVersion': e.textVersion,
  'scopeVersion': e.scopeVersion,
  'scope': [for (final c in e.aiScope) c.wire]..sort(),
  'decidedAt': e.decidedAt.toUtc().toIso8601String(),
};

/// L2-173: the health consent stands on the device first, the server learns of
/// it afterwards. Until then nothing of health leaves the device.
abstract final class HealthConsentReport {
  /// True while a health consent [account] gave here has not reached the
  /// server in this run of the app, also when it was taken back since: both
  /// arrive together. False for a person who never gave it.
  static bool waits(
    String account, {
    ConsentStore store = const SecureSettingsConsentStore(),
  }) {
    final sent = ConsentProcessMemory.sent(account) ?? '';
    return store
        .read()
        .history(ConsentPurpose.health, accountId: account)
        .any(
          (e) =>
              e.granted && !sent.contains(jsonEncode(consentDecisionWire(e))),
        );
  }
}
