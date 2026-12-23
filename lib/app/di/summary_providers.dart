import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/data/repositories/summary_repository.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart' as domain;
import 'package:lifeos/domain/summary/summary_recompute_runner.dart';
import 'package:lifeos/application/summary/summary_orchestrator.dart';
import 'package:lifeos/application/summary/summary_event_listener.dart';
import 'package:lifeos/application/providers/event_bus_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/domain/core/clock.dart';

/// Composition root: summary repository and orchestrator (no domain imports of data/core/database).
final summaryRepositoryProvider = Provider<SummaryRepository>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  final db = ref.watch(appDatabaseProvider);
  return SummaryRepository(db);
});

final summaryOrchestratorProvider = Provider<SummaryRecomputeRunner>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final repo = ref.watch(summaryRepositoryProvider);
  final habits = ref.watch(habitRepositoryProvider);

  // v2 L-069 — alışkanlıklar haftalık özete BURADAN girer.
  //
  // Alışkanlıklar Hive'da (`life_habit_logs`), rutinler Drift'te. Domain-saf
  // hesaplayıcı Hive'a uzanamadığı için okuma kompozisyon köküne konur;
  // hesaplayıcı yalnız kendisine VERİLEN listeyi sayar. Kutu açık değilse
  // `HabitRepository` boş liste döner — uydurma sayı üretilmez.
  return SummaryOrchestrator(
    db,
    repo,
    const SystemClock(),
    habitLogReader: (from, to) async {
      // Alışkanlık kutusu açılamazsa TÜM özet hesabı çökmemeli.
      //
      // Bu bilinçli bir istisna: normalde başarısızlığı yutmak yasak
      // (L-046). Ama burada yutulan şey kullanıcının YAZIMI değil,
      // yardımcı bir OKUMA girdisi — veri Hive'da güvende, yalnız bu
      // toplamaya katılmıyor. Alternatif, bir Hive sorunu yüzünden
      // uyku/su/çalışma metriklerinin de kaybolmasıydı; o daha kötü.
      // Yanlış beyan riski YOK: ekran alışkanlık satırını yalnız sayım
      // > 0 iken çiziyor, okunamayan durum "0 alışkanlık" diye
      // gösterilmiyor — hiç gösterilmiyor.
      // `null` = okuma BAŞARISIZ (bilinmiyor). Orkestratör bunu görünce
      // mevcut satırı EZMİYOR — bilinmeyeni 0 diye yazmak, ekrandaki
      // alışkanlık satırını sessizce yok ederdi (adversarial tur R2).
      try {
        await habits.ensureBoxOpen();
      } catch (_) {
        return null;
      }
      if (!habits.isReady) return null;
      final out = <dynamic>[];
      for (
        var d = DateTime(from.year, from.month, from.day);
        !d.isAfter(to);
        d = DateTime(d.year, d.month, d.day + 1)
      ) {
        out.addAll(habits.getLogsForDate(d));
      }
      return out;
    },
  );
});

final summaryEventListenerProvider = Provider<SummaryEventListener>((ref) {
  final bus = ref.watch(domainEventBusProvider);
  final runner = ref.watch(summaryOrchestratorProvider);
  final listener = SummaryEventListener(bus, runner);
  listener.listen();
  ref.onDispose(() => listener.dispose());
  return listener;
});

final currentWeeklySummaryProvider =
    FutureProvider.family<domain.WeeklySummary?, String>((ref, startDate) {
      final repo = ref.watch(summaryRepositoryProvider);
      return repo.getWeeklySummary(startDate);
    });
