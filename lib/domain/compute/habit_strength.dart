/// v2 L2.1 — dereceli alışkanlık gücü (0-100), programlı-gün ekseninde.
///
/// Binary streak'in kırılgan anlatısını yumuşatır (02 araştırma raporu — Loop
/// "habit strength" deseni): yakın günler üstel ağırlıkla daha çok sayılır
/// (yarı-ömür [halfLifeDays] programlı gün). Tek kaçırma gücü AZALTIR ama
/// asla SIFIRLAMAZ — şefkat modeli, sayıyla.
///
/// Kurallar:
/// - Haftalık rutinlerde program-dışı günler hesaba hiç girmez (eksen dışı).
/// - Bugün henüz işaretlenmemişse pencere DÜNDEN başlar (bekleyen gün cezası
///   yok — streak'teki pending kuralıyla tutarlı).
/// - Veri penceresi: son [windowScheduledDays] programlı gün.
library;

import 'dart:convert';
import 'dart:math' as math;

double computeHabitStrength({
  required Set<String> completedDayKeys, // 'YYYY-MM-DD'
  required DateTime today,
  required String frequencyType,
  required String specificDaysJson,
  Set<String> skippedDayKeys = const {}, // bilinçli atlama (L2.2): eksen dışı
  int windowScheduledDays = 28,
  double halfLifeDays = 7,
}) {
  if (windowScheduledDays <= 0) return 0;

  Set<int>? weekdays; // null = daily
  if (frequencyType != 'daily') {
    try {
      weekdays = (jsonDecode(specificDaysJson) as List)
          .map((e) => e as int)
          .toSet();
      if (weekdays.isEmpty) weekdays = null;
    } catch (_) {
      weekdays = null;
    }
  }

  String keyOf(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  var anchor = DateTime(today.year, today.month, today.day);
  // Bekleyen bugün cezası yok: bugün işaretli değilse pencere dünden başlar.
  if (!completedDayKeys.contains(keyOf(anchor))) {
    anchor = anchor.subtract(const Duration(days: 1));
  }

  var weightedDone = 0.0;
  var weightTotal = 0.0;
  var counted = 0;
  for (var i = 0; counted < windowScheduledDays && i < 366; i++) {
    final day = anchor.subtract(Duration(days: i));
    if (weekdays != null && !weekdays.contains(day.weekday)) continue;
    final k = keyOf(day);
    // Bilinçli atlanan gün paydaya girmez (ceza yok; completion kazanır).
    if (skippedDayKeys.contains(k) && !completedDayKeys.contains(k)) continue;
    final w = math.pow(0.5, counted / halfLifeDays).toDouble();
    weightTotal += w;
    if (completedDayKeys.contains(k)) weightedDone += w;
    counted++;
  }

  if (weightTotal == 0) return 0;
  return (100 * weightedDone / weightTotal).clamp(0.0, 100.0);
}
