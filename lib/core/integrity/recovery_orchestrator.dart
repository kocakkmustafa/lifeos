import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';

enum RecoveryOption { retry, wipe, diagnostics, support }

class RecoveryOrchestrator {
  static bool _isStoredKeyInvalidLength(String type) =>
      type.contains('stored key has invalid length');

  /// LIFE-142: encrypted local data is on disk but its key was never recorded
  /// (phone change / restore without keychain). Recognizes the typed failure
  /// and its serialized form; the UI shows fixed, localized guidance and never
  /// the raw exception text.
  ///
  /// Also covers the SQLCipher "key id recorded, key body missing" state
  /// ([EncryptionKeyUnavailableException]): the user's situation and the right
  /// guidance are the same, and the screen must not offer reset as the way out.
  static bool isLocalDataKeyMissing(Object? failure) {
    // LIFE-234: the box opener wraps key failures in a typed error; the
    // user's situation is decided by its cause.
    if (failure is EncryptedBoxKeyUnavailableException) {
      return isLocalDataKeyMissing(failure.cause);
    }
    if (failure is LocalDataKeyMissingException ||
        failure is EncryptionKeyUnavailableException) {
      return true;
    }
    final type = failure?.toString().toLowerCase() ?? '';
    return type.contains('localdatakeymissingexception') ||
        type.contains('encryptionkeyunavailableexception');
  }

  /// Access denied is not evidence that the stored key or encrypted data is bad.
  /// Keep the typed failure at the UI boundary; recognize serialized older errors
  /// as well, without treating any unrelated mention of "key" as corruption.
  static bool isKeyAccessUnavailable(Object? failure) {
    // LIFE-234: a box that refused to open without its key is a key-access
    // problem (retry; reset would not bring the key back), unless the cause
    // says the key was never recorded (handled by [isLocalDataKeyMissing]).
    if (failure is EncryptedBoxKeyUnavailableException) {
      final cause = failure.cause;
      if (cause == null) return true;
      if (isLocalDataKeyMissing(cause)) return false;
      if (cause is HiveKeyUnavailableException) {
        return isKeyAccessUnavailable(cause);
      }
      return true;
    }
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
    // Retrying cannot create a key that never came over; reset is the user's
    // own last resort and is never recommended by the app.
    if (isLocalDataKeyMissing(failureType)) return RecoveryOption.support;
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
    if (isLocalDataKeyMissing(failureType)) {
      // Fixed text, no raw exception; the screen uses localized strings.
      return 'Your data is on this phone, but its security key is missing.';
    }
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
