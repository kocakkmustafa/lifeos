import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/past_record_visibility.dart';

/// FK4 — "Geçen yıl bugün": bir yıl önceki günün onaylı kayıtlarından anı.
///
/// Yalnız kullanıcının kendi kaydettikleri (metrik değerleri ve günlük
/// notları) gösterilir; çıkarım, yorum ya da AI yok. Kaynak tarihin kendisi.
/// O gün kayıt yoksa yüzey hiç görünmez.
///
/// L2-097: a value of a health or finance kind is shown only when the person
/// turned that memory category on; a kind whose area is not known is never
/// shown; feelings ([kTwoStepKinds]) stand apart in [feelings] and the card
/// shows them only after one more tap ([pastRecordVisible]).
class OnThisDay {
  const OnThisDay({
    required this.date,
    required this.metrics,
    required this.notes,
    this.feelings = const {},
  });

  /// Bir yıl önceki gün (yerel takvim günü).
  final DateTime date;

  /// tür → o günün değeri, tür adına göre sıralı.
  final Map<String, double> metrics;

  /// Feelings of that day (mood, energy, anxiety), shown in a second step.
  final Map<String, double> feelings;

  /// O günün günlük notları, kısaltılmış (en çok [kOnThisDayMaxNotes]).
  final List<String> notes;
}

const int kOnThisDayMaxNotes = 2;
const int kOnThisDayNoteLength = 140;

/// Bir yıl önceki aynı takvim günü; 29 Şubat artık olmayan yılda 28 Şubat.
DateTime oneYearBefore(DateTime today) {
  final y = today.year - 1;
  final lastDay = DateTime(y, today.month + 1, 0).day;
  return DateTime(y, today.month, today.day > lastDay ? lastDay : today.day);
}

String _key(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String _snippet(String text) {
  final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (t.length <= kOnThisDayNoteLength) return t;
  return '${t.substring(0, kOnThisDayNoteLength).trimRight()}…';
}

/// [byKindDay]: tür → `YYYY-MM-DD` → değer (onaylı kayıtlar).
/// [kindAreas]: tür → its cells' areas; a kind not in it is not known.
/// [routineKinds]: kinds with a cell from a habit; they count as health.
/// [enabledSensitive]: the memory categories the person turned on.
/// [journal]: günlük girdileri (tarih + metin).
OnThisDay? onThisDay({
  required DateTime today,
  required Map<String, Map<String, double>> byKindDay,
  required Map<String, Set<LifeDomain>> kindAreas,
  required Set<String> routineKinds,
  required Set<String> enabledSensitive,
  required List<({DateTime date, String content})> journal,
}) {
  final day = oneYearBefore(today);
  final key = _key(day);
  final metrics = <String, double>{};
  final feelings = <String, double>{};
  for (final kind in byKindDay.keys.toList()..sort()) {
    final value = byKindDay[kind]![key];
    if (value == null) continue;
    final areas = pastKindAreas(
      kind,
      kindAreas[kind],
      fromRoutine: routineKinds.contains(kind),
    );
    if (!pastRecordVisible(areas, enabledSensitive)) {
      continue;
    }
    (kTwoStepKinds.contains(kind) ? feelings : metrics)[kind] = value;
  }
  final notes = [
    for (final e in journal)
      if (_key(e.date) == key && e.content.trim().isNotEmpty)
        _snippet(e.content),
  ].take(kOnThisDayMaxNotes).toList();
  if (metrics.isEmpty && notes.isEmpty && feelings.isEmpty) return null;
  return OnThisDay(
    date: day,
    metrics: metrics,
    notes: notes,
    feelings: feelings,
  );
}
