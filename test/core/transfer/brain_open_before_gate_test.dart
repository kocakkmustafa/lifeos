import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/transfer/transfer_runtime.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';

// YENİ-53 (a) · `main.dart` Brain veri tabanını taşıma kapısından ÖNCE açar.
// Bu güvenli olmalı: kapı bir geri yüklemeyi sürdürürken `live.close()` →
// `PrivateDataResources.closeAll()` önce açık Brain bağlantısını kapatır
// (dosyalar değiştirilmeden önce); abandon/başarısız yolda yeniden açılır.

class _TrackedBrain extends BrainDatabase {
  _TrackedBrain() : super(NativeDatabase.memory());
  int closes = 0;
  @override
  Future<void> close() {
    closes++;
    return super.close();
  }
}

void main() {
  test('kapı canlı veriyi kapatırken erken açılmış Brain da kapanır', () async {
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
    container.read(privateDataErasureProvider); // main.dart:~229 ile aynı

    final owner = container.read(brainPersistenceOwnerProvider)!;
    expect(owner.database, same(brain));

    // Kapının kullandığı canlı veri köprüsü (TransferBootGate → servis).
    final live = AppTransferLiveData();
    await live.close();

    expect(
      brain.closes,
      1,
      reason: 'erken açılan Brain, geri yükleme dosyalara dokunmadan kapanmalı',
    );
    expect(
      () => owner.database,
      throwsStateError,
      reason: 'kapatılmış Brain kullanılamaz',
    );

    // Bırakma yolu: kaynaklar yeniden açılır.
    await container.read(privateDataErasureProvider).reopenAfterErasure();
    expect(reopens, 1);
    expect(owner.database, isNot(same(brain)));
    expect(HiveService.isInitialized, isFalse);
  });
}
