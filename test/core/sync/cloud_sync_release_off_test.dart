// Gizlilik politikası: "bu sürümde bulut eşzamanlama sunulmuyor". Mevcut
// senkron yolu kayıtları şifresiz yazar; yayın derlemesinde hiçbir koşulda
// çalışmamalı. 26 Temmuz 2026 öncesi sürümlerde giriş senkronu kendiliğinden
// açıyordu (e69d14e1); o kullanıcılarda kalan tercih de sıfırlanır.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/sync_enabled_provider.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory dir;

  setUp(() async {
    SyncService.debugCloudSyncAvailableOverride = null;
    dir = await Directory.systemTemp.createTemp('lifeos_sync_off_');
    await HiveService.initForTesting(dir.path);
    // Eski sürümden kalan açık tercih.
    await HiveService.updateScopedMeta({'syncEnabled': true});
  });

  tearDown(() async {
    await Hive.close();
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    await dir.delete(recursive: true);
  });

  test('yayın bayrağı varsayılan kapalı', () {
    expect(kCloudSyncAvailable, isFalse);
    expect(SyncService.cloudSyncAvailable, isFalse);
  });

  test('eski açık tercih senkronu açmaz ve sıfırlanır', () async {
    expect(SyncService.isEnabled, isFalse);
    await SyncService.dropUnavailableSyncPreference();
    expect(HiveService.readScopedMeta()['syncEnabled'], isFalse);
  });

  test('syncNow ağa gitmeden tercihi sıfırlar', () async {
    await SyncService.syncNow();
    expect(HiveService.readScopedMeta()['syncEnabled'], isFalse);
  });

  test('tercih yeniden açılamaz', () async {
    await SyncService.setEnabled(true);
    expect(HiveService.readScopedMeta()['syncEnabled'], isFalse);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(syncEnabledProvider), isFalse);
    await c.read(syncEnabledProvider.notifier).setEnabled(true);
    expect(c.read(syncEnabledProvider), isFalse);
    expect(HiveService.readScopedMeta()['syncEnabled'], isFalse);
  });

  test('açılış eski tercihi sıfırlar; arayüz senkronu açmaz', () {
    // Açılış adımları `BootPreparation.run`da (LIFE-226); BootScreen onu çağırır.
    final boot = File(
      'lib/features/system/recovery/boot_preparation.dart',
    ).readAsStringSync();
    expect(boot, contains('SyncService.dropUnavailableSyncPreference()'));
    expect(
      File('lib/features/system/recovery/boot_screen.dart').readAsStringSync(),
      contains('BootPreparation.run('),
    );
    // Uygulama kodunda senkronu tek yer açar: anahtarların kurulması, yalnız
    // eşitlemesi olan derlemede (encrypted_sync_turn_on_test.dart). Giriş rıza
    // değildir.
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      if (RegExp(
        r'(syncEnabledProvider\.notifier\)\.setEnabled\(\s*true|SyncService\.setEnabled\(\s*true|EncryptedSyncFlags\.setEnabled\(\s*true)',
      ).hasMatch(src)) {
        offenders.add(f.path);
      }
    }
    expect(offenders, ['lib/app/di/sync_keys_binding.dart']);
  });
}
