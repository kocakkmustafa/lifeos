import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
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
}) =>
    [
      brainRepositoryProvider.overrideWithValue(DriftBrainRepository(db)),
      semanticIndexProvider.overrideWithValue(DriftSemanticIndex(db)),
      brainStorageModeProvider.overrideWithValue(mode),
    ];
