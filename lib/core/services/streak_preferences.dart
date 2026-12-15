import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/utils/date_keys.dart';

/// D5 (LIFE-128) — seri tercihi, TEK doğruluk kaynağı.
///
/// - [enabled]: seri gösterilsin mi. Kayıtlı değer YOKSA `false` (yeni kurulum
///   varsayılanı kapalı).
/// - [pausedSince]: açık duraklatmanın başladığı yerel gün anahtarı
///   (`yyyy-MM-dd`); duraklatma yoksa `null`.
/// - [pausedRanges]: sürdürülmüş (kapanmış) duraklatma aralıkları; seri
///   motoruna verilir ki duraklatma öncesi seri devam etsin.
class StreakPreferences {
  final bool enabled;
  final String? pausedSince;
  final List<StreakPauseRange> pausedRanges;

  const StreakPreferences({
    this.enabled = false,
    this.pausedSince,
    this.pausedRanges = const [],
  });

  bool get paused => pausedSince != null;

  /// Gün [dayKey] duraklatılmış mı (nötr gün)? Açık duraklatma:
  /// `pausedSince <= dayKey <= todayKey`; kapalı aralıklar: `contains`.
  bool isPausedDay(String dayKey, String todayKey) {
    final since = pausedSince;
    if (since != null &&
        dayKey.compareTo(since) >= 0 &&
        dayKey.compareTo(todayKey) <= 0) {
      return true;
    }
    return pausedRanges.any((r) => r.contains(dayKey));
  }

  /// Hesap sınıfları için saf yoklama: `DateTime` gününü yerel gün anahtarına
  /// çevirir. [now] bugünü belirler (test için enjekte edilebilir).
  bool Function(DateTime day) pausedPredicate({DateTime? now}) {
    final todayKey = dateKeyFromDate(now ?? DateTime.now());
    return (day) => isPausedDay(dateKeyFromDate(day), todayKey);
  }
}

/// Kalıcılık: SharedPreferences ilkel anahtarları (mentor_notice_preferences
/// kalıbı). Drift/Hive şeması değişmez.
class StreakPreferencesNotifier extends AsyncNotifier<StreakPreferences> {
  static const enabledKey = 'streak.enabled';
  static const pausedSinceKey = 'streak.pausedSince';

  /// Kapanmış aralıklar: `"başlangıç|bitiş"` dizeleri.
  static const rangesKey = 'streak.pausedRanges';

  static StreakPreferences read(SharedPreferences prefs) {
    final ranges = <StreakPauseRange>[];
    for (final raw in prefs.getStringList(rangesKey) ?? const <String>[]) {
      final parts = raw.split('|');
      if (parts.length == 2) {
        ranges.add(StreakPauseRange(start: parts[0], end: parts[1]));
      }
    }
    return StreakPreferences(
      enabled: prefs.getBool(enabledKey) ?? false,
      pausedSince: prefs.getString(pausedSinceKey),
      pausedRanges: ranges,
    );
  }

  @override
  Future<StreakPreferences> build() async =>
      read(await SharedPreferences.getInstance());

  Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(enabledKey, value)) {
      throw StateError('Streak preference was not saved');
    }
    state = AsyncData(read(prefs));
  }

  /// Bugünden ([now], test için enjekte edilebilir) itibaren duraklat.
  Future<void> pause({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(pausedSinceKey) != null) return;
    final key = dateKeyFromDate(now ?? DateTime.now());
    if (!await prefs.setString(pausedSinceKey, key)) {
      throw StateError('Streak pause was not saved');
    }
    state = AsyncData(read(prefs));
  }

  /// Sürdür: açık duraklatma, dünü de içerecek biçimde kapanmış aralığa
  /// çevrilir; bugün yeniden canlıdır. Aynı gün duraklat+sürdür boş aralıktır.
  Future<void> resume({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final since = prefs.getString(pausedSinceKey);
    if (since == null) return;
    final today = now ?? DateTime.now();
    // Takvim günü aritmetiği: 24 saat çıkarmak yaz saati geçişinde yanlış güne
    // düşer (ilerleme gününden sonraki gece yarısı − 24 sa = iki gün önce).
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final end = dateKeyFromDate(yesterday);
    if (since.compareTo(end) <= 0) {
      final ranges = [
        ...(prefs.getStringList(rangesKey) ?? const <String>[]),
        '$since|$end',
      ];
      if (!await prefs.setStringList(rangesKey, ranges)) {
        throw StateError('Streak pause range was not saved');
      }
    }
    if (!await prefs.remove(pausedSinceKey)) {
      throw StateError('Streak resume was not saved');
    }
    state = AsyncData(read(prefs));
  }
}

final streakPreferencesProvider =
    AsyncNotifierProvider<StreakPreferencesNotifier, StreakPreferences>(
      StreakPreferencesNotifier.new,
      retry: (_, _) => null,
    );
