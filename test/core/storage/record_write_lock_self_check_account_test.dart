// L2-030: the account changes while the self check waits for a record lock:
// its write goes to neither account.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/health/data_self_check.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  const account = 'first-account';
  const other = 'second-account';

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_self_check_acct_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(account);
  });

  tearDown(() async {
    RecordWriteLock.locker = null;
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  void stillThisAccount() {
    if (ScopeService.currentUserId() != account) {
      throw const BackupOperationCancelled();
    }
  }

  test('the default category is not created in the other account', () async {
    // The saved category is missing, so the self check writes it again: a
    // write that the re-read of the other account's rows does not stop.
    await HiveService.updateScopedMeta({'uncategorizedCategoryId': 'u-saved'});
    var switched = 0;
    RecordWriteLock.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) {
          if (ids.contains('u-saved')) {
            switched++;
            ScopeService.setCurrentUserId(other);
          }
          return body();
        };

    await expectLater(
      runSelfCheck(checkCurrent: stillThisAccount),
      throwsA(isA<BackupOperationCancelled>()),
    );

    expect(switched, 1);
    expect(HiveService.readTracker('u-saved'), isNull);
    ScopeService.setCurrentUserId(account);
    expect(HiveService.readTracker('u-saved'), isNull);
  });
}
