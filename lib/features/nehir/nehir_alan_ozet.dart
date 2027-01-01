// LIFE-UX-05e — Alanlar derin katmanı: alan başına tek satır özet.
// Salt-okunur; yalnız MEVCUT sağlayıcıları okur (veri taşınmaz/yeniden
// yazılmaz). Okunamayan ya da boş kaynak `null` olur → satırda özet çizilmez
// (hata ve boşluk ayrımı kullanıcıya yük bindirmez).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_sensitive.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart'
    show activeRoutinesProvider;

/// Alan başına sayılar; `null` = okunamadı. `0` değerleri çizilmez.
class NehirAlanOzeti {
  const NehirAlanOzeti({
    this.islemBugun,
    this.saglikBugun,
    this.calismaDk,
    this.rutin,
    this.calismaRutin,
    this.varlik,
    this.varlikVade,
  });
  final int? islemBugun;
  final int? saglikBugun;
  final int? calismaDk;
  final int? rutin;
  final int? calismaRutin;
  final int? varlik;
  final int? varlikVade;

  static const bos = NehirAlanOzeti();

  /// Without sensitive records only the study minutes and the routines that
  /// are left stay.
  NehirAlanOzeti hassassiz() =>
      NehirAlanOzeti(calismaDk: calismaDk, rutin: calismaRutin);
}

Future<T?> _dene<T>(Future<T> Function() f) async {
  try {
    return await f();
  } on Object {
    return null;
  }
}

/// Her kaynak bağımsızdır ve paralel okunur: biri hata verirse/takılırsa
/// yalnız o alanın özeti düşer (`null`), diğerleri çizilir.
final nehirAlanOzetProvider = FutureProvider.autoDispose<NehirAlanOzeti>((
  ref,
) async {
  final islemF = _dene(() => ref.watch(todayTransactionsProvider.future));
  final calismaF = _dene(() => ref.watch(todayStudyLogsProvider.future));
  final rutinF = _dene(() => ref.watch(activeRoutinesProvider.future));
  final varlikF = _dene(() => ref.watch(assetsListProvider.future));
  final vadeF = _dene(() => ref.watch(assetDueItemsProvider.future));
  int? saglik;
  try {
    saglik = ref
        .watch(nehirSaglikKayitlariProvider(ref.watch(appDayProvider)))
        .length;
  } on Object {
    saglik = null;
  }
  final islem = await islemF;
  final calisma = await calismaF;
  final rutinler = await rutinF;
  final varliklar = await varlikF;
  final vadeler = await vadeF;
  return NehirAlanOzeti(
    islemBugun: islem?.length,
    saglikBugun: saglik,
    calismaDk: calisma?.fold<int>(0, (t, r) => t + r.minutesStudied),
    rutin: rutinler?.length,
    calismaRutin: rutinler?.where(nehirRutinHassasDegil).length,
    varlik: varliklar?.length,
    varlikVade: vadeler?.where((r) => r.status == AssetDueStatus.due).length,
  );
});
