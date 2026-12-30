import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

/// Yapay zekâ sohbetinin yazdığı uyku (`healthDailyLogs.sleepHours`, saat),
/// gün başına dakika olarak. Salt okur; veri yoksa ya da okunamazsa boş harita.
///
/// `autoDispose`: ekran kapanınca düşer, sohbet yazınca da `invalidate`
/// edilir (chat_page, ai_journal_entry_screen); bayat uyku göstermez.
final aiSleepMinutesProvider =
    FutureProvider.autoDispose<Map<DateTime, double>>((ref) async {
      // L2-080: a night deleted from its list takes this copy along.
      ref.watch(healthEntryChangesProvider);
      // A record removed from the search results or restored: read again.
      ref.watch(appRefreshProvider);
      try {
        final logs = await ref
            .watch(healthReadRepositoryProvider)
            .getHealthDailyLogsPaginated(limit: 40);
        final out = <DateTime, double>{};
        for (final l in logs) {
          final d = DateTime.tryParse(l.date);
          if (d == null || l.sleepHours <= 0) continue;
          out[DateTime(d.year, d.month, d.day)] = l.sleepHours * 60;
        }
        return out;
      } catch (_) {
        return const {};
      }
    });
