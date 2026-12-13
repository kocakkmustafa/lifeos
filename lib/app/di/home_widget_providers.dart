import 'dart:async' show unawaited;

import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';

/// v2 L9.2 mühür fix (P1) — composition root: `RoutineRepository`'nin
/// merkezî mutasyon kancasını (`onMutated`) ana ekran widget güncellemesine
/// bağlar. Tek merkezî tetik — `RoutineRepository` widget'ı hiç import
/// ETMEZ (bkz. `routine_repository.dart`), yalnız bir callback alır; bu
/// dosya iki tarafı birbirine bağlayan TEK yer, katman ayrımı böyle korunur.
///
/// Böylece yeni bir tamamlama/silme/düzenleme yüzeyi eklendiğinde
/// (NowCard, rutin detay, health-sync oto-tamamlama, vb.) widget kablosunu
/// ayrıca çağırmak GEREKMEZ — repository'nin her mutasyonu otomatik tetikler.
final homeWidgetWiringOverrides = <Override>[
  routineRepositoryProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    // YENİ-15: hesap değişince repository (ve ona bağlı widget servisi)
    // yeniden kurulur; eski hesabın örneği yeni hesapta yaşamaz.
    ref.watch(accountScopeProvider);
    return RoutineRepository(
      db,
      onMutated: () {
        // DİKKAT: ref.read DEĞİL, ref.container.read. homeWidgetServiceProvider
        // bu repo'yu watch'lıyor (servis→repo kenarı); buradan ref.read ile
        // okumak ters kenarı (repo→servis) kurar ve Riverpod her mutasyonda
        // CircularDependencyError fırlatır — widget mutasyon-anı güncellemesi
        // sessizce ölürdü (yalnız boot yazımı çalışıyordu; 2026-07-24 iOS
        // simülatör canlı testinde yakalandı, Android'i de etkiliyordu).
        // container.read kök-seviye okumadır, bağımlılık kenarı KURMAZ.
        unawaited(ref.container.read(homeWidgetServiceProvider).updateToday());
      },
    );
  }),
];
