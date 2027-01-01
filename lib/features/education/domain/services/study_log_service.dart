import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/education_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/study_story_writes.dart'
    show firstSessionIdOf;

/// v2 L-028/L-030/L-040 — çalışma süresinin TEK YAZAR yolu.
///
/// Eğitim modülünde iki paralel dünya vardı: (1) eski Hive yığını
/// (`education_trackers` + `DailySummary.education.focusedMinutes`) — hiçbir
/// yazarı olmayan, dolayısıyla YAPISAL olarak hep boş; (2) Drift v20 yığını
/// (`Courses` + `StudyDailyLogs`) — kurs CRUD'u canlı ama çalışma logunu
/// yalnız AI yolu yazıyor, o da bozuk. Kanonik olan (2)'dir; bu servis onun
/// tek giriş kapısıdır.
///
/// **L-040 (bu oturumda kanıtlandı):** `ai_entry_apply_service` çalışma logunu
/// `courseId: action.courseName` ile yazıyordu — kurs ADI, FK'lı ID kolonuna.
/// `PRAGMA foreign_keys = ON` açık olduğu için insert
/// `FOREIGN KEY constraint failed (787)` veriyor ve çağıran `catch (_) {}` ile
/// SESSİZCE yutuyordu → AI ile girilen her çalışma kaydı %100 kayboluyordu.
/// Bu servis adı ID'ye çözerek (gerekirse kursu kullanıcının kendi
/// kelimeleriyle oluşturarak) o sınıfı kapatır.
class StudyLogService {
  StudyLogService(this._db, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid(),
      _writes = EducationWrites(_db, uuid: uuid);

  final AppDatabase _db;
  final Uuid _uuid;

  /// L2-042: every write goes through the write gate (owner taken once).
  final EducationWrites _writes;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Kurs ADINI mevcut bir kurs ID'sine çözer (büyük/küçük harf duyarsız,
  /// soft-delete hariç).
  Future<String?> resolveCourseId(
    String? courseName, {
    OwnerAtWrite? owner,
  }) async {
    final name = courseName?.trim() ?? '';
    if (name.isEmpty) return null;
    final who = owner ?? OwnerAtWrite.now();

    final courses = await (selectOf(
      _db,
      who,
      _db.courses,
    )..where((t) => t.deletedAt.isNull())).get();
    final lower = name.toLowerCase();
    for (final c in courses) {
      if (c.id == name) return c.id; // zaten ID verilmişse aynen kabul
      if (c.name.trim().toLowerCase() == lower) return c.id;
    }
    return null;
  }

  /// Bir çalışma oturumunu kalıcı yazar.
  ///
  /// [courseId] doğrudan verilebilir (ekrandaki seçici) ya da [courseName]
  /// çözülür. Hedef kurs bulunamazsa **yazmaz ve `false` döner** — sessiz
  /// yutma YOK; çağıran kullanıcıya durumu söyleyebilir.
  ///
  /// L2-094: with [createCourseIfMissing] a course that is not there is made
  /// in the person's own words TOGETHER with this session, one record, so the
  /// session's deletion and its undo know the course came with it. [note] is
  /// kept with the session.
  Future<bool> logStudy({
    required int minutes,
    String? courseId,
    String? courseName,
    bool createCourseIfMissing = false,
    DateTime? date,
    bool completed = true,
    String? note,
  }) async {
    if (minutes <= 0) return false;
    // One owner for the lookup, a course made here and the log.
    final owner = OwnerAtWrite.now();

    var resolved = courseId;
    if (resolved != null) {
      final exists =
          await (selectOf(_db, owner, _db.courses)
                ..where((t) => t.id.equals(resolved!) & t.deletedAt.isNull())
                ..limit(1))
              .getSingleOrNull();
      if (exists == null) resolved = null;
    }
    resolved ??= await resolveCourseId(courseName, owner: owner);
    final now = DateTime.now();
    final day = dayKey(date ?? now);
    if (resolved == null) {
      final name = courseName?.trim() ?? '';
      if (name.isEmpty || !createCourseIfMissing) return false;
      final id = _uuid.v4();
      final at = now.toUtc();
      await _writes.insertCourseStart(
        owner,
        CoursesCompanion.insert(
          id: id,
          name: name,
          type: 'self_study',
          startDate: dayKey(now),
          createdAt: at,
          updatedAt: at,
        ),
        StudyDailyLogsCompanion.insert(
          // Says which session the course came with.
          id: firstSessionIdOf(id),
          date: day,
          courseId: id,
          minutesStudied: minutes,
          completed: completed,
          note: Value(note),
          createdAt: at,
          updatedAt: at,
        ),
      );
      return true;
    }

    // The course is checked again inside the write (owner taken once): a
    // course deleted or of another person in between writes nothing.
    return _writes.insertStudyLog(
      owner,
      StudyDailyLogsCompanion.insert(
        id: _uuid.v4(),
        date: day,
        courseId: resolved,
        minutesStudied: minutes,
        completed: completed,
        note: Value(note),
        createdAt: now.toUtc(),
        updatedAt: now.toUtc(),
      ),
    );
  }

  /// [start]–[end] (dahil) aralığındaki çalışma logları, eski→yeni.
  Future<List<StudyDailyLogData>> logsBetween(
    DateTime start,
    DateTime end,
  ) async {
    final s = dayKey(start);
    final e = dayKey(end);
    return (_db.selectOwn(_db.studyDailyLogs)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) => t.date.isBiggerOrEqualValue(s))
          ..where((t) => t.date.isSmallerOrEqualValue(e))
          ..orderBy([(t) => OrderingTerm(expression: t.date)]))
        .get();
  }

  /// Gün → toplam dakika (ısı haritası + haftalık özet için).
  Future<Map<String, int>> minutesByDay(DateTime start, DateTime end) async {
    final logs = await logsBetween(start, end);
    final out = <String, int>{};
    for (final l in logs) {
      out[l.date] = (out[l.date] ?? 0) + l.minutesStudied;
    }
    return out;
  }

  /// Kurs id → toplam dakika (analitik ve haftalık değerlendirme): aynı adlı
  /// iki kurs iki ayrı satırdır. Kursu silinmiş oturumlar boş id altında
  /// toplanır.
  Future<Map<String, int>> minutesByCourseId(
    DateTime start,
    DateTime end,
  ) async {
    final logs = await logsBetween(start, end);
    final live = await courseNames();
    final out = <String, int>{};
    for (final l in logs) {
      final id = live.containsKey(l.courseId) ? l.courseId : '';
      out[id] = (out[id] ?? 0) + l.minutesStudied;
    }
    return out;
  }

  /// Kurs adı → toplam dakika. Kursu silinmiş oturumların adı boştur; ekran
  /// ona `eduSessionName` der.
  Future<Map<String, int>> minutesByCourse(DateTime start, DateTime end) async {
    final byId = await minutesByCourseId(start, end);
    final nameById = await courseNames();
    final out = <String, int>{};
    byId.forEach((id, minutes) {
      final name = nameById[id] ?? '';
      out[name] = (out[name] ?? 0) + minutes;
    });
    return out;
  }

  /// Silinmemiş kursların id → ad eşlemesi.
  Future<Map<String, String>> courseNames() async {
    final courses = await (_db.selectOwn(
      _db.courses,
    )..where((t) => t.deletedAt.isNull())).get();
    return {for (final c in courses) c.id: c.name};
  }
}

final studyLogServiceProvider = Provider<StudyLogService>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  return StudyLogService(ref.watch(appDatabaseProvider));
});

/// Bugünün çalışma oturumları — Pomodoro ekranı bunu okur (oturumlar artık
/// ekrandan çıkınca uçmaz).
final todayStudyLogsProvider = FutureProvider<List<StudyDailyLogData>>((
  ref,
) async {
  ref.watch(appDayProvider);
  final now = DateTime.now();
  return ref.watch(studyLogServiceProvider).logsBetween(now, now);
});

/// Seçili aralığın GERÇEK çalışma istatistiği — analitik ekranının kaynağı.
///
/// v2 L-030 — `/education/analytics` paywall'lı olduğu hâlde eski Hive
/// tracker yığınından besleniyordu; o yığının HİÇBİR yazarı olmadığı için
/// ekran yapısal olarak asla dolamıyordu (premium vaat karşılıksız). Artık
/// Pomodoro'nun ve AI kaydının yazdığı kanonik `StudyDailyLogs`'tan okur.
class StudyRangeStats {
  const StudyRangeStats({
    required this.totalMinutes,
    required this.activeDays,
    required this.streakDays,
    required this.byCourse,
  });

  final int totalMinutes;

  /// Aralıkta çalışma kaydı olan gün sayısı.
  final int activeDays;

  /// Bugünden geriye kesintisiz çalışılan gün sayısı.
  final int streakDays;

  /// Kurs başına bir satır: adı ve dakikası (çoktan aza sıralı).
  final List<({String name, int minutes})> byCourse;

  bool get isEmpty => totalMinutes <= 0;
}

/// Analitiğin okuduğu aralık: **son 30 gün** (bugün dahil).
///
/// Denetim bulgusu: eskiden `educationRangeProvider` okunuyordu; onun
/// başlangıç değeri "içinde bulunulan hafta" (Pzt–Paz) ve ekranda aralık
/// seçici YOK — oysa başlık "30 günün haritası" diyor. Geçen hafta 40 saat
/// çalışmış bir Pro kullanıcı Pazartesi sabahı boş ekran görüyordu.
const kEducationStatsWindowDays = 30;

final educationRangeStatsProvider = FutureProvider<StudyRangeStats>((
  ref,
) async {
  ref.watch(appDayProvider);
  final svc = ref.watch(studyLogServiceProvider);
  // LIFE-128: duraklatılmış gün atlanır (ne kırar ne sayılır). Yüklenirken/
  // hatada tercih null → duraklatma yok. İlk await'ten ÖNCE izlenir.
  final isPaused = ref
      .watch(streakPreferencesProvider)
      .value
      ?.pausedPredicate();
  final end = DateTime.now();
  final start = DateTime(
    end.year,
    end.month,
    end.day,
  ).subtract(const Duration(days: kEducationStatsWindowDays - 1));

  final byDay = await svc.minutesByDay(start, end);
  final byCourseMap = await svc.minutesByCourseId(start, end);
  final nameById = await svc.courseNames();
  final total = byDay.values.fold<int>(0, (s, v) => s + v);
  final activeDays = byDay.values.where((v) => v > 0).length;

  // Seri: bugünden (veya dün — bugün henüz çalışılmamış olabilir) geriye
  // kesintisiz çalışılan gün sayısı. Aralıktan bağımsız okunur ki "seri"
  // kavramı filtreye göre değişmesin.
  final today = DateTime.now();
  final wide = await svc.minutesByDay(
    DateTime(today.year, today.month, today.day - 365),
    today,
  );
  var streak = 0;
  // DST güvenliği: `Duration(days: 1)` saat-değişimi olan günde takvim
  // gününü atlayabilir/tekrarlayabilir → seri yanlış kopar. Takvim
  // aritmetiği kullanılır (L7'deki DST düzeltmesinin aynısı).
  var cursor = DateTime(today.year, today.month, today.day);
  if ((wide[StudyLogService.dayKey(cursor)] ?? 0) <= 0) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  final floor = DateTime(today.year, today.month, today.day - 365);
  while (!cursor.isBefore(floor)) {
    if (isPaused != null && isPaused(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
      continue;
    }
    if ((wide[StudyLogService.dayKey(cursor)] ?? 0) <= 0) break;
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }

  final byCourse =
      byCourseMap.entries
          .map((e) => (name: nameById[e.key] ?? '', minutes: e.value))
          .where((e) => e.minutes > 0)
          .toList()
        ..sort((a, b) => b.minutes.compareTo(a.minutes));

  return StudyRangeStats(
    totalMinutes: total,
    activeDays: activeDays,
    streakDays: streak,
    byCourse: byCourse,
  );
});

/// Son 90 günün gün→dakika haritası (geçmiş ekranının ısı haritası).
final studyHeatmapProvider = FutureProvider<Map<String, int>>((ref) async {
  ref.watch(appDayProvider);
  final now = DateTime.now();
  return ref
      .watch(studyLogServiceProvider)
      .minutesByDay(now.subtract(const Duration(days: 89)), now);
});
