import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/security/ios_simulator_keychain.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

// L2-026: readable journal lines of older versions leave the preferences at
// the start, without their day being opened.
class _CancelsOnce extends FlutterSecureStorage {
  _CancelsOnce();
  var writes = 0;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (++writes == 1) throw const BackupOperationCancelled();
    await super.write(key: key, value: value);
  }
}

class _FailsFor extends FlutterSecureStorage {
  const _FailsFor(this.part);
  final String part;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (key.contains(part)) throw StateError('synthetic');
    await super.write(key: key, value: value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const secure = FlutterSecureStorage();

  setUp(() {
    iosSimulatorKeychainOverride = false;
    FlutterSecureStorage.setMockInitialValues({
      'gratitude_2026-01-02_l1': 'newer',
    });
    SharedPreferences.setMockInitialValues({
      'gratitude_2026-01-01_l1': 'one',
      'gratitude_2026-01-01_l3': 'three',
      'gratitude_2026-01-02_l1': 'older',
      'unrelated': 'stays',
    });
  });
  tearDown(resetIosSimulatorKeychainCache);

  test('every day moves; a newer line is kept, other keys stay', () async {
    await const GratitudeJournalStore().migrateAllDays();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'unrelated'});
    expect(await secure.readAll(), {
      'gratitude_2026-01-01_l1': 'one',
      'gratitude_2026-01-01_l3': 'three',
      'gratitude_2026-01-02_l1': 'newer',
    });
  });

  test('a day cancelled by a session change is moved once more', () async {
    await GratitudeJournalStore(secure: _CancelsOnce()).migrateAllDays();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'unrelated'});
    expect(
      await secure.readAll(),
      containsPair('gratitude_2026-01-01_l1', 'one'),
    );
  });

  test('a line that cannot be stored stays; other days still move', () async {
    await const GratitudeJournalStore(
      secure: _FailsFor('01-01_l1'),
    ).migrateAllDays();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('gratitude_2026-01-01_l1'), 'one');
    expect(prefs.containsKey('gratitude_2026-01-02_l1'), isFalse);
  });
}
