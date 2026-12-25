import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';

/// FK1 / K5 — proaktif mentör bildirimi. Karar: varsayılan GÜNLÜK;
/// kullanıcı haftalığa çevirebilir ya da kapatabilir.
///
/// Bildirim yalnız onaylı kayıtlardan türemiş, kaynağı (gün sayısı) belli bir
/// hafıza olgusu varken kurulur ([MemoryFact.isDerived]). Metni sabittir:
/// olgunun cümlesini ve sayısını taşımaz, uygulamada okunacağını söyler.
enum MentorNoticeFrequency { daily, weekly, off }

const mentorNoticeHour = 20;
const mentorNoticeMinute = 30;

/// Sonraki ateşleme anı; [MentorNoticeFrequency.off] için null. Haftalık
/// Cumartesi akşamıdır (Pazar 20:00 finans yansımasıyla çakışmasın).
/// L2-103: kriz kartı bu çalışmada gösterildiyse ([CrisisPause]) de null:
/// otomatik mentör notu kurulmaz, bekleyen iptal edilir.
DateTime? mentorNoticeFireTime({
  required DateTime now,
  required MentorNoticeFrequency frequency,
}) {
  if (frequency == MentorNoticeFrequency.off) return null;
  if (CrisisPause.active) return null;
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

/// Bildirimin haber verdiği olgu. Yalnız türetilmiş, silinmemiş, iki
/// kaynağı olan ve hassas kategorisi açık olgular aday olur. Gün gün
/// sırayla döner (hep aynı olgu seçilmesin); sıra kimliğe göre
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
                f.inUse &&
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

/// Onboarding vaadi: "günde en fazla 1 bildirim". Rutin hatırlatması olan
/// kullanıcıda mentör notu ayrı bir bildirim olmaz; mentör saatine en yakın
/// hatırlatmanın ("taşıyıcı") metnine eklenir. Hatırlatma yoksa not tek
/// başına gider.
///
/// [reminderMinutes]: rutin kimliği → hatırlatmanın gün içindeki dakikası.
/// Eşitlikte kimlik sırası belirler (her açılışta aynı taşıyıcı).
String? mentorNoticeCarrier(Map<String, int> reminderMinutes) {
  if (reminderMinutes.isEmpty) return null;
  const target = mentorNoticeHour * 60 + mentorNoticeMinute;
  final ids = reminderMinutes.keys.toList()..sort();
  String? best;
  int? bestGap;
  for (final id in ids) {
    final gap = (reminderMinutes[id]! - target).abs();
    if (bestGap == null || gap < bestGap) {
      best = id;
      bestGap = gap;
    }
  }
  return best;
}

/// Not taşıyıcı hatırlatmaya gömülür mü? Yalnız günlükte: hatırlatma her
/// gün tekrarlandığı için haftalık bir not ona gömülürse ya her gün tekrar
/// eder ya da hiç gelmez. Haftalıkta not, kendi gününde tek seferlik ayrı
/// bildirimdir (yine en çok bir mentör notu).
bool mentorNoticeMergesIntoRoutine(MentorNoticeFrequency frequency) =>
    frequency == MentorNoticeFrequency.daily;
