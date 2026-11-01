import 'package:lifeos/core/security/hive_encryption_service.dart';

enum RecoveryOption { retry, wipe, diagnostics, support }

class RecoveryOrchestrator {
  static bool _isStoredKeyInvalidLength(String type) =>
      type.contains('stored key has invalid length');

  /// Access denied is not evidence that the stored key or encrypted data is bad.
  /// Keep the typed failure at the UI boundary; recognize serialized older errors
  /// as well, without treating any unrelated mention of "key" as corruption.
  static bool isKeyAccessUnavailable(Object? failure) {
    if (failure is HiveKeyUnavailableException) {
      return !_isStoredKeyInvalidLength(failure.reason.toLowerCase());
    }
    final type = failure?.toString().toLowerCase() ?? '';
    if (type.contains('hivekeyunavailableexception:')) {
      return !_isStoredKeyInvalidLength(type);
    }
    return type.contains('errsecmissingentitlement') ||
        (type.contains('-34018') &&
            (type.contains('keychain') ||
                type.contains('secure storage') ||
                type.contains('application-identifier')));
  }

  static bool _isConfirmedKeyMismatch(String type) =>
      _isStoredKeyInvalidLength(type) ||
      type.contains('cipher mismatch') ||
      type.contains('invalid encryption key') ||
      type.contains('wrong encryption key') ||
      type == 'invalid key';

  static RecoveryOption getRecommendedOption(Object? failureType) {
    if (failureType == null || isKeyAccessUnavailable(failureType)) {
      return RecoveryOption.retry;
    }
    final type = failureType.toString().toLowerCase();
    if (_isConfirmedKeyMismatch(type)) return RecoveryOption.wipe;
    if (type.contains('corruption') ||
        type.contains('io') ||
        type.contains('migration')) {
      return RecoveryOption.diagnostics;
    }
    return RecoveryOption.retry;
  }

  static String getInstruction(Object? failureType) {
    if (failureType == null) return 'Try restarting the app.';
    if (isKeyAccessUnavailable(failureType)) {
      return 'The app cannot access the security key for your data right now. '
          'Retry when secure storage is available, or contact support. '
          'Resetting local data will not restore key access.';
    }
    final type = failureType.toString().toLowerCase();
    if (_isConfirmedKeyMismatch(type)) {
      return 'The security key for your data is invalid. A factory reset may be required.';
    }
    if (type.contains('corruption')) {
      return 'Data corruption detected. Run diagnostics to attempt repair.';
    }
    if (type.contains('migration')) {
      return 'An error occurred during a database update.';
    }
    return 'An unknown error occurred ($failureType).';
  }
}
