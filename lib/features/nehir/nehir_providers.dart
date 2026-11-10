// LIFE-UX-04 — Gün Nehri durumu. `todayDateProvider`'a ASLA dokunulmaz
// (ADR-D01 §2): seçili gün yalnız burada yaşar.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart'
    show activeRoutinesProvider;
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

class NehirSeciliGun extends Notifier<DateTime> {
  @override
  DateTime build() => nehirBugun();

  void sec(DateTime gun) => state = nehirGunu(gun);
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
