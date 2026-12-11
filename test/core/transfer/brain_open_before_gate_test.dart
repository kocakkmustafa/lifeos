import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/core/transfer/transfer_runtime.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

// YENİ-53 (a) · `main.dart` Brain veri tabanını taşıma kapısından ÖNCE açar.
// Bu güvenli olmalı: kapı yarım kalmış geri yüklemeyi sürdürürken servis
// `live.close()` → `PrivateDataResources.closeAll()` ile açık Brain bağlantısını
// dosyalara dokunmadan önce kapatır; bırakma yolunda yeniden açılır.
// Test GERÇEK kapı yolunu sürer: TransferBootGate.run → TransferRestoreService
// .resumeIfNeeded → AppTransferLiveData.close.

class _TrackedBrain extends BrainDatabase {
  _TrackedBrain() : super(NativeDatabase.memory());
  int closes = 0;
  @override
  Future<void> close() {
    closes++;
    return super.close();
  }
}

class _NoKeys implements TransferKeyStore {
  @override
  Future<Map<String, String>> readTransferKeys() async => {};
  @override
  Future<String?> read(String name) async => null;
  @override
  Future<void> write(String name, String value) async {}
  @override
  Future<void> delete(String name) async {}
}

void main() {
  test('kapı yarım geri yüklemeyi sürdürürken erken açılmış Brain kapanır, '
      'bırakmada yeniden açılır', () async {
    final dir = await Directory.systemTemp.createTemp('lifeos_brain_gate_');
    addTearDown(() => dir.deleteSync(recursive: true));
    // Yarım kalmış geri yükleme işareti (hazırlık dizini yok: sürdürme
    // başarısız olur, ama `live.close()` ondan ÖNCE çağrılır).
    File('${dir.path}/${TransferRestoreService.markerName}').writeAsStringSync(
      jsonEncode({
        'state': 'placing',
        'staging': 'tasima_hazirlik_1',
        'yana': 'lifeos_yana_2026-12-11',
        'createdAt': '2026-12-11T00:00:00.000Z',
      }),
    );
    Future<TransferRestoreService> factory() async => TransferRestoreService(
      documentsDir: dir,
      supportDir: dir,
      keyStore: _NoKeys(),
      live: AppTransferLiveData(),
    );

    final brain = _TrackedBrain();
    var reopens = 0;
    final container = ProviderContainer(
      overrides: persistentBrainOverrides(
        brain,
        mode: BrainStorageMode.encrypted,
        reopen: () async {
          reopens++;
          return BrainOpenResult(
            BrainDatabase(NativeDatabase.memory()),
            BrainStorageMode.encrypted,
          );
        },
      ),
    );
    addTearDown(container.dispose);
    container.read(privateDataErasureProvider); // main.dart ile aynı kayıt
    final owner = container.read(brainPersistenceOwnerProvider)!;
    expect(owner.database, same(brain));

    final outcome = await TransferBootGate.run(factory: factory);

    expect(outcome, TransferGateOutcome.failed);
    expect(
      brain.closes,
      1,
      reason: 'erken açılan Brain, geri yükleme dosyalara dokunmadan kapanmalı',
    );
    expect(() => owner.database, throwsStateError);

    // Bırakma yolu: kaynaklar yeniden açılır (kapının gerçek yeniden açıcısı).
    await TransferBootGate.abandon(factory: factory);
    expect(reopens, 1);
    expect(owner.database, isNot(same(brain)));
  });
}
