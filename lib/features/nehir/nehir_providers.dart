// LIFE-UX-04 — Gün Nehri durumu. `todayDateProvider`'a ASLA dokunulmaz
// (ADR-D01 §2): seçili gün yalnız burada yaşar.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart'
    show dailyEntryRepositoryProvider, healthEntriesProvider;
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_sensitive.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart'
    show activeRoutinesProvider;
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

class NehirSeciliGun extends Notifier<DateTime> {
  final _gun = ChosenDay();

  /// Bugünde duran gün dönümünde yeni güne geçer; seçilmiş başka gün kalır.
  @override
  DateTime build() => _gun.resolve(ref.watch(appDayProvider));

  void sec(DateTime gun) {
    final g = nehirGunu(gun);
    _gun.choose(g, current: ref.read(appDayProvider));
    state = g;
  }

  /// Elle en son seçilen gün (gün dönümünde kendiliğinden gelinen değil).
  DateTime? get secilen => _gun.picked;
}

/// Yalnız tarih; varsayılan bugün.
final nehirSeciliGunProvider = NotifierProvider<NehirSeciliGun, DateTime>(
  NehirSeciliGun.new,
);

/// Boş durum örnek cümlesi → Anlat/Sor girdisine yazılır (GÖNDERİLMEZ).
class NehirOnDoldur extends Notifier<String?> {
  @override
  String? build() => null;

  void koy(String metin) => state = metin;
  void tuket() => state = null;
}

final nehirOnDoldurProvider = NotifierProvider<NehirOnDoldur, String?>(
  NehirOnDoldur.new,
);

class NehirZoomDurumu extends Notifier<NehirZoom> {
  @override
  NehirZoom build() => NehirZoom.gun;

  void sec(NehirZoom zoom) => state = zoom;
}

final nehirZoomProvider = NotifierProvider<NehirZoomDurumu, NehirZoom>(
  NehirZoomDurumu.new,
);

/// Salt-okunur okuma indeksi. Kaynaklar yalnız doğrulanabilir olanlardır:
/// aktif rutinler + RoutineLogs ve onaylı adaylar (`confirmedFor`).
final nehirIndeksProvider = FutureProvider.autoDispose<NehirIndeks>((
  ref,
) async {
  ref.watch(financeOwnerEpochProvider);
  // Silinen kaydın cümlesi nehirde kalmaz.
  CaptureSentences.changes.addListener(ref.invalidateSelf);
  ref.onDispose(
    () => CaptureSentences.changes.removeListener(ref.invalidateSelf),
  );
  final repo = ref.watch(routineRepositoryProvider);
  final rutinler = await ref.watch(activeRoutinesProvider.future);
  final tamamlanan = <String, Set<String>>{};
  final atlanan = <String, Set<String>>{};
  for (final r in rutinler) {
    // logsForRoutine son 365 günü okur; daha eski günler boş görünür.
    for (final l in await repo.logsForRoutine(r.id)) {
      if (l.completed) {
        (tamamlanan[l.date] ??= <String>{}).add(r.id);
      } else if (l.skipped) {
        (atlanan[l.date] ??= <String>{}).add(r.id);
      }
    }
  }
  List<CaptureCandidate> adaylar;
  try {
    adaylar = (await ref
        .watch(captureCandidateStoreProvider)
        .confirmedFor(currentCaptureOwnerRef()));
    adaylar = adaylar.where((c) => c.canPersist).toList();
  } on Object {
    adaylar = const [];
  }
  return NehirIndeks(
    rutinler: rutinler,
    tamamlanan: tamamlanan,
    atlanan: atlanan,
    adaylar: adaylar,
  );
});

/// Seçili günün sağlık günlüğü kayıtları (Hive; kutu açık değilse boş).
/// `todayDateProvider`'a DOKUNMAZ: gün parametredir.
final nehirSaglikKayitlariProvider =
    Provider.family<List<DailyEntry>, DateTime>((ref, gun) {
      if (!ref.watch(nehirHassasProvider)) return const [];
      if (!ref.watch(dailyEntryRepositoryProvider).isReady) return const [];
      return ref.watch(healthEntriesProvider(nehirGunu(gun)));
    });

/// Sağlık günlüğü → nehir satırı (su). Spec §6: saat UYDURULMAZ.
/// - Satırın günü `e.date`'tir (çağıran o günün kayıtlarını verir).
/// - Saat yalnız ELLE girişte ve `createdAt`'in yerel günü == `date` iken
///   kullanılır (ölçüm anı güvenilir sayılır). Geriye dönük girişte ya da
///   cihaz kaynaklı kayıtta `createdAt` senkron/giriş anıdır → saatsiz
///   ("Gün içi"); "Cihazdan" etiketi korunur.
/// - Yalnız elle giriş "Gerçekleşen" olur; cihaz → "Cihazdan"; diğer
///   kaynaklar (ör. `ai_estimated`) onaysız tahmindir → "Algılandı".
List<NehirSatir> nehirSaatliSatirlar(
  List<DailyEntry> kayitlar, {
  required String Function(int ml) suBasligi,
}) {
  final out = <NehirSatir>[];
  for (final e in kayitlar) {
    if (e.trackerType != TrackerTypes.hydrationMl) continue;
    final t = e.createdAt.toLocal();
    final manuel = e.source == EntrySources.manual;
    final guvenilirSaat = manuel && nehirGunu(t) == nehirGunu(e.date);
    out.add(
      NehirSatir(
        id: 'saglik:${e.id}',
        baslik: suBasligi(e.value.round()),
        durum: manuel
            ? NehirDurum.gerceklesen
            : (e.source == 'device'
                  ? NehirDurum.cihazdan
                  : NehirDurum.algilandi),
        saatDk: guvenilirSaat ? t.hour * 60 + t.minute : null,
      ),
    );
  }
  return out;
}
