import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_legacy_claim.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';

/// Beynin O ANKİ gerçek depolama durumu.
///
/// v2 L-027 — şifreli açılış başarısız olursa factory sessizce bellek-içi
/// DB'ye düşüyordu (uygulama açılsın diye, bilinçli tasarım) ama arayüz
/// KOŞULSUZ "%100 cihazında, şifreli" diyor ve kurulum ekranı her durumda
/// "X hücre oluşturuldu" başarı mesajı veriyordu. Kullanıcı, o oturumda
/// yazdığı hiçbir şeyin kalıcı olmadığını öğrenemiyordu. Bu enum, iddiayı
/// kanıta bağlar.
enum BrainStorageMode {
  /// `brain.sqlite` sqlite3mc ile açıldı — kalıcı ve şifreli.
  encrypted,

  /// Şifreli açılış başarısız oldu → bellek-içi DB. Uygulama çalışır ama
  /// bu oturumda beyne yazılanlar kalıcı DEĞİLDİR.
  inMemoryFallback,
}

class BrainOpenResult {
  const BrainOpenResult(this.db, this.mode);
  final BrainDatabase db;
  final BrainStorageMode mode;
}

/// Boot-opened databases are owned, not immortal overrideWithValue handles.
/// Reopening after key removal must use the real encrypted opener again.
final class BrainPersistenceOwner {
  BrainPersistenceOwner(BrainDatabase db, BrainStorageMode mode, this._reopen)
    : _open = BrainOpenResult(db, mode);

  BrainOpenResult? _open;
  final Future<BrainOpenResult> Function()? _reopen;
  Future<void>? _closing;

  BrainDatabase get database =>
      _open?.db ?? (throw StateError('Brain storage is closed'));
  BrainStorageMode get mode => _open?.mode ?? BrainStorageMode.inMemoryFallback;

  Future<void> close() {
    if (_closing case final pending?) return pending;
    final old = _open;
    return _closing = () async {
      try {
        await old?.db.close();
        if (identical(_open, old)) _open = null;
      } finally {
        _closing = null;
      }
    }();
  }

  Future<void> reopen() async {
    if (_closing case final pending?) await pending;
    if (_open != null) return;
    _open =
        await (_reopen?.call() ??
            Future.value(
              BrainOpenResult(
                BrainDatabase(NativeDatabase.memory()),
                BrainStorageMode.inMemoryFallback,
              ),
            ));
  }
}

final brainPersistenceOwnerProvider = Provider<BrainPersistenceOwner?>(
  (ref) => null,
);

/// Varsayılan **kanıtsız** durumdur: boot override'ı gelmedikçe (ör. testler,
/// beyin katmanı hiç kurulamamış boot) beyin in-memory varsayılanlarla
/// çalışır — bu yüzden varsayılan "şifreli" DEĞİL, "kalıcı değil"dir.
/// İddia yalnız kanıtlandığında yükseltilir.
final brainStorageModeProvider = Provider<BrainStorageMode>(
  (ref) => BrainStorageMode.inMemoryFallback,
);

/// Kalıcı (Drift) beyin yığınını DI'a takmak için Riverpod override'ları.
///
/// Uygulama boot'unda (app/di) açılmış bir [BrainDatabase] ile çağrılır:
/// `ProviderScope(overrides: persistentBrainOverrides(db), child: App())`.
/// Böylece in-memory varsayılanlar Drift impl'leriyle değişir; üst katman
/// (`brainServiceProvider`, `graphRagRetrieverProvider`...) HİÇ değişmez.
///
/// [mode] gerçek açılış sonucudur: bellek-içi düşüşte de Drift impl'leri
/// takılır (repo arayüzü aynıdır) ama durum arayüze DÜRÜSTÇE taşınır.
List<Override> persistentBrainOverrides(
  BrainDatabase db, {
  // Denetim bulgusu: varsayılan `encrypted` idi — `mode` geçmeyi unutan
  // gelecekteki bir çağıran "şifreli" iddiasını SESSİZCE kurardı. Varsayılan
  // kanıtsız taraftır; iddia yalnız açıkça geçilerek yükseltilir.
  BrainStorageMode mode = BrainStorageMode.inMemoryFallback,
  Future<BrainOpenResult> Function()? reopen,
}) {
  final owner = BrainPersistenceOwner(db, mode, reopen);
  return [
    brainPersistenceOwnerProvider.overrideWith((ref) {
      ref.onDispose(() => unawaited(owner.close()));
      return owner;
    }),
    brainStoreProvider.overrideWith((ref) {
      final db = ref.watch(brainPersistenceOwnerProvider)!.database;
      final store = BrainStore(
        repository: DriftBrainRepository(db),
        index: DriftSemanticIndex(db),
        erase: db.eraseAll,
        legacyClaimant: BrainLegacyClaim.resolve,
        deletesUnclaimed: BrainLegacyClaim.deletesUnclaimed,
      );
      ref.onDispose(store.dispose);
      return store;
    }),
    brainStorageModeProvider.overrideWith(
      (ref) => ref.watch(brainPersistenceOwnerProvider)!.mode,
    ),
  ];
}
