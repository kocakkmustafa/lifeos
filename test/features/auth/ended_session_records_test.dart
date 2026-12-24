// L2-121: the server ended this phone's session. Every record of the account
// is still on the phone and comes back with the next sign-in.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import '../../support/auth_sdk_fixture.dart';

/// The next refresh of the token, as the SDK does it before the token runs out.
Future<void> _refresh(AuthSdkFixture fixture) async {
  await fixture.client.auth.refreshSession().then<void>(
    (_) {},
    onError: (Object _) {},
  );
  await pumpEventQueue();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every record of the account stays on the phone and is there again '
      'after the next sign-in', () async {
    final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
    final dir = await Directory.systemTemp.createTemp('lifeos_l2_121_');
    final fixture = AuthSdkFixture();
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    Future<void> boot() =>
        HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    try {
      await fixture.initialize();
      expect(ScopeService.currentUserId(), 'user-a');
      await boot();
      const day = '2026-11-08';
      await HiveService.writeHealthEntry(day, {'dateKey': day, 'steps': 4200});
      await HiveService.addDailyLog({
        'id': 'log-a',
        'timestamp': '2026-11-08T10:00:00.000',
      });
      List<Object?> logs() => [
        for (final e in HiveService.readDailyLogs(DateTime(2026, 11, 8)))
          e['id'],
      ];
      expect(HiveService.readHealthEntry(day)?['steps'], 4200);
      expect(logs(), ['log-a']);

      fixture.sessionEnded = true;
      await _refresh(fixture);
      expect(ScopeService.currentUserId(), isNull);
      expect(HiveService.readHealthEntry(day), isNull);
      expect(logs(), isEmpty);
      // What the signed-out person writes does not touch the account's day.
      await HiveService.writeHealthEntry(day, {'dateKey': day, 'steps': 7});

      // The phone restarts signed out, then the same person signs in.
      await boot();
      fixture.sessionEnded = false;
      await fixture.authAs('user-a');
      await pumpEventQueue();
      expect(ScopeService.currentUserId(), 'user-a');
      expect(HiveService.readHealthEntry(day)?['steps'], 4200);
      expect(logs(), ['log-a']);
    } finally {
      await fixture.dispose();
      EncryptedBoxOpener.debugCipherProvider = null;
      await Hive.close();
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
  });
}
