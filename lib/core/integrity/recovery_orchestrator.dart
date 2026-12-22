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
    // L2-013-R1: the database key read throws the bare plugin error
    // ([EncryptionKeyManager]); "could not read" is never "no key".
    return type.contains('platformexception(') ||
        type.contains('errsecmissingentitlement') ||
        (type.contains('-34018') &&
            (type.contains('keychain') ||
                type.contains('secure storage') ||
                type.contains('application-identifier')));
  }

  /// SQLITE_PERM, BUSY, LOCKED, NOMEM, READONLY, IOERR, FULL, CANTOPEN.
  /// CORRUPT (11) and NOTADB (26) are deliberately absent.
  static const _temporarySqliteCodes = {3, 5, 6, 7, 8, 10, 13, 14};

  /// L2-013-R1: faults that waiting or freeing space can solve. Erasing does
  /// not solve them, so the screen offers no reset. Read from the text because
  /// the cause arrives wrapped (migrator, background isolate, rollback point).
  /// Anything not positively recognized is NOT temporary: `read:` and
  /// `verification` of the rollback point can also mean a damaged file.
  static bool isTemporaryFault(Object? failure) {
    final type = failure?.toString() ?? '';
    if (type.contains(
      RegExp('FileSystemException|Path(NotFound|Access|Exists)Exception'),
    )) {
      return true;
    }
    if (type.contains('FinanceRollbackPointUnavailable') &&
        type.contains(RegExp('open: |wal not empty'))) {
      return true;
    }
    final code = RegExp(r'SqliteException\((\d+)\)').firstMatch(type)?.group(1);
    return code != null &&
        _temporarySqliteCodes.contains(int.parse(code) & 0xFF);
  }

  /// SQLITE_IOERR itself and its read results (READ, SHORT_READ, DATA,
  /// CORRUPTFS). A full disk, a lock or a failed write is not in the list.
  static const _readFaultSqliteCodes = {10, 266, 522, 8202, 8458};

  /// L2-013: normally temporary, but a broken Android key store or a damaged
  /// spot in the phone's storage gives the same error on every start. The
  /// fault alone never proves it; the screen also asks how often it was seen
  /// ([FailureJournal.recordStuckStart]).
  static bool mayBePermanent(Object? failure) {
    final cause = failure is EncryptedBoxKeyUnavailableException
        ? failure.cause
        : null;
    final type = '$failure $cause'.toLowerCase();
    if (isKeyAccessUnavailable(failure)) {
      // A build signed without its key access: only an update solves it.
      return !type.contains('errsecmissingentitlement') &&
          !type.contains('-34018');
    }
    if (!isTemporaryFault(failure)) return false;
    if (type.contains(RegExp(r'errno = 5\b'))) return true;
    final code = RegExp(r'sqliteexception\((\d+)\)').firstMatch(type)?.group(1);
    return code != null && _readFaultSqliteCodes.contains(int.parse(code));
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
    if (failureType == null ||
        isKeyAccessUnavailable(failureType) ||
        isTemporaryFault(failureType)) {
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
