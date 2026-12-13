// LIFE-245 #5: sağlık sağlayıcılarının profil önbelleği hesap değişince
// (app.dart appRefresh bump eder) başka hesabın yaş/cinsiyetini tutmaz.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final key = List<int>.generate(32, (i) => (i * 3 + 1) % 256);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_245_health_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    await HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(key));
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test(
    'hesap değişip appRefresh bump edilince önceki hesabın yaşı kalmaz',
    () async {
      ScopeService.setCurrentUserId('hesap-a');
      await HiveService.writeUserProfile({
        'birthDate': DateTime(1960, 1, 1).toIso8601String(),
        'gender': 'erkek',
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen(preventiveRemindersProvider, (_, _) {});
      addTearDown(sub.close);
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await Future<void>.delayed(Duration.zero);
        }
      }

      await settle();
      expect(container.read(preventiveRemindersProvider), isNotEmpty);

      ScopeService.setCurrentUserId('hesap-b');
      container.read(appRefreshProvider.notifier).bump();
      await settle();
      expect(container.read(preventiveRemindersProvider), isEmpty);
    },
  );
}
