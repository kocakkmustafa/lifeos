// The two routes that read the encrypted boxes, at 200 % text on a small
// screen, Turkish and Arabic. A real temporary Hive; the adult declaration and
// onboarding are written so the router does not redirect. Companion of
// every_route_text_scale_rtl_test.dart.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';

import 'route_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late Directory dir;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('a11y_routes_');
    final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${dir.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('a11y-user');
    await HiveService.writeAgeDeclaration('adult');
    await HiveService.writeMedicalDisclaimerAccepted(true);
    await HiveService.writeOnboardingCompleted(true);
  });
  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await db.close();
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    try {
      await dir.delete(recursive: true);
    } catch (_) {}
  });

  for (final locale in const ['tr', 'ar']) {
    for (final path in needsHive) {
      testWidgets(
        '$locale $path at 200 % on 320 x 568',
        timeout: const Timeout(Duration(minutes: 2)),
        (t) async {
          expect(
            await openRouteAt200(t, db, path, locale),
            isEmpty,
            reason: '$locale $path',
          );
        },
      );
    }
  }
}
