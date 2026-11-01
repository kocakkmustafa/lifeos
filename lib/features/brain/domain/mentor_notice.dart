import 'package:lifeos/domain/ai/memory_fact.dart';

/// FK1 / K5 — proaktif mentör bildirimi. Kurucu kararı: varsayılan GÜNLÜK;
/// kullanıcı haftalığa çevirebilir ya da kapatabilir.
///
/// Bildirim metni yalnız onaylı kayıtlardan türemiş hafıza olgusundan
/// kurulur ([MemoryFact.isDerived]) ve kaynağını (gün sayısı) yazar. Uygun
/// olgu yoksa bildirim kurulmaz: kayda dayanmayan cümle gönderilmez.
enum MentorNoticeFrequency { daily, weekly, off }

const mentorNoticeHour = 20;
const mentorNoticeMinute = 30;

/// Sonraki ateşleme anı; [MentorNoticeFrequency.off] için null. Haftalık
/// Cumartesi akşamıdır (Pazar 20:00 finans yansımasıyla çakışmasın).
DateTime? mentorNoticeFireTime({
  required DateTime now,
  required MentorNoticeFrequency frequency,
}) {
  if (frequency == MentorNoticeFrequency.off) return null;
  final daysAhead = frequency == MentorNoticeFrequency.weekly
      ? (DateTime.saturday - now.weekday) % 7
      : 0;
  var at = DateTime(
    now.year,
    now.month,
    now.day + daysAhead,
    mentorNoticeHour,
    mentorNoticeMinute,
  );
  if (!at.isAfter(now)) {
    at = DateTime(
      at.year,
      at.month,
      at.day + (frequency == MentorNoticeFrequency.weekly ? 7 : 1),
      mentorNoticeHour,
      mentorNoticeMinute,
    );
  }
  return at;
}

/// Bildirimde kullanılacak olgu. Yalnız türetilmiş, silinmemiş, iki
/// kaynağı olan ve hassas kategorisi açık olgular aday olur. Gün gün
/// sırayla döner (aynı cümle her akşam tekrarlanmasın); sıra kimliğe göre
/// kararlıdır.
MemoryFact? pickMentorNoticeFact(
  List<MemoryFact> facts, {
  required DateTime fireAt,
  required Set<String> enabledSensitive,
}) {
  final pool =
      facts
          .where(
            (f) =>
                f.isDerived &&
                !f.deleted &&
                f.sourceRefs.length == 2 &&
                f.positive != null &&
                (f.sensitive == null || enabledSensitive.contains(f.sensitive)),
          )
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id));
  if (pool.isEmpty) return null;
  final day = DateTime(
    fireAt.year,
    fireAt.month,
    fireAt.day,
  ).difference(DateTime(2026)).inDays;
  return pool[day % pool.length];
}

/// Olgunun dayandığı gün sayısı (kanonik içerikteki `n=`); bulunamazsa null.
int? mentorNoticeSampleSize(MemoryFact fact) {
  final m = RegExp(r'\(n=(\d+),').firstMatch(fact.content);
  return m == null ? null : int.tryParse(m.group(1)!);
}
