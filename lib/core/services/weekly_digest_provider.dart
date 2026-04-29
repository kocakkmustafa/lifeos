import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/weekly_digest_service.dart';

// ─── WEEKLY DIGEST PROVIDER ──────────────────────────────────────────────────

/// Computes the [WeeklyDigest] for the current week.
///
/// Re-evaluates whenever [appRefreshProvider] bumps (data change signal).
final weeklyDigestProvider = FutureProvider<WeeklyDigest>((ref) async {
  ref.watch(appRefreshProvider);
  try {
    return WeeklyDigestService.generate();
  } catch (_) {
    return WeeklyDigest.empty();
  }
});

/// Computes the [WeeklyDigest] for a specific date's week.
final weeklyDigestForDateProvider =
    FutureProvider.family<WeeklyDigest, DateTime>((ref, date) async {
  ref.watch(appRefreshProvider);
  try {
    return WeeklyDigestService.generate(referenceDate: date);
  } catch (_) {
    return WeeklyDigest.empty();
  }
});
