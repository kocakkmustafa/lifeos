import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';

/// v2 L-028b — haftalık çalışma planının KALICI yazım yolu.
///
/// `/education/weekly-plan` "Plan kaydedildi!" diyordu ama `updateWeeklyPlan`
/// yalnız bellek state'ini güncelliyordu; besleyici `educationProvider`
/// kursları HER ZAMAN `const []` döndürdüğü için ekran zaten boştu. Plan artık
/// `StudyPrograms` tablosuna yazılır ve ekran açılışında geri okunur.
///
/// [kWeeklyBucket] bilinçli bir sentinel'dir: kullanıcı haftalık TOPLAM hedef
/// giriyor, günlere dağıtmıyor. Güne dağıtılmış bir program uydurmak (ör.
/// 7'ye bölmek) beyan edilmemiş veri üretmek olurdu.
class StudyPlanService {
  StudyPlanService(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  static const kWeeklyBucket = 'weekly';

  /// Kurs id → haftalık planlanan dakika.
  Future<Map<String, int>> loadWeeklyPlan() async {
    final rows = await (_db.selectOwn(_db.studyPrograms)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) => t.scheduledDay.equals(kWeeklyBucket)))
        .get();
    return {for (final r in rows) r.courseId: r.plannedMinutes};
  }

  /// Planı yazar. 0 dakikalık satır plandan ÇIKARILIR (soft-delete) —
  /// "0 saat hedef" diye bir kayıt tutmak kullanıcıyı yanıltır.
  ///
  /// Var olmayan kurs id'leri sessizce atlanır (FK ihlali yerine): tablo
  /// `Courses`'a FK'lı.
  Future<int> saveWeeklyPlan(Map<String, int> minutesByCourse) async {
    final courses = await (_db.selectOwn(_db.courses)
          ..where((t) => t.deletedAt.isNull()))
        .get();
    final validIds = {for (final c in courses) c.id};
    final existing = await (_db.selectOwn(_db.studyPrograms)
          ..where((t) => t.scheduledDay.equals(kWeeklyBucket)))
        .get();
    final idByCourse = {for (final r in existing) r.courseId: r.id};

    final now = DateTime.now().toUtc();
    var written = 0;

    for (final entry in minutesByCourse.entries) {
      if (!validIds.contains(entry.key)) continue;
      final rowId = idByCourse[entry.key];
      if (entry.value <= 0) {
        if (rowId != null) {
          await (_db.updateOwn(_db.studyPrograms)
                ..where((t) => t.id.equals(rowId)))
              .write(StudyProgramsCompanion(
                  deletedAt: Value(now), updatedAt: Value(now)));
        }
        continue;
      }
      await _db.into(_db.studyPrograms).insert(
            StudyProgramsCompanion.insert(
              id: rowId ?? _uuid.v4(),
              courseId: entry.key,
              scheduledDay: kWeeklyBucket,
              plannedMinutes: entry.value,
              createdAt: now,
              updatedAt: now,
              deletedAt: const Value(null),
            ),
            mode: InsertMode.insertOrReplace,
          );
      written++;
    }
    return written;
  }
}

final studyPlanServiceProvider = Provider<StudyPlanService>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  return StudyPlanService(ref.watch(appDatabaseProvider));
});

/// Kayıtlı haftalık plan (kurs id → dakika) — ekran açılışında okunur.
final weeklyStudyPlanProvider = FutureProvider<Map<String, int>>(
  (ref) => ref.watch(studyPlanServiceProvider).loadWeeklyPlan(),
);

/// Bir konunun bu haftaki planı ve gerçekleşeni.
class WeeklySubjectProgress {
  const WeeklySubjectProgress({
    required this.name,
    required this.actualMinutes,
    required this.plannedMinutes,
  });

  final String name;
  final int actualMinutes;
  final int plannedMinutes;

  /// Plan yoksa oran YOK (null) — hedefsiz konuya not vermek uydurma olur.
  double? get ratio =>
      plannedMinutes > 0 ? actualMinutes / plannedMinutes : null;
}

/// Haftalık değerlendirmenin GERÇEK verisi.
///
/// Denetim bulgusu: bu ekran hiçbir yazarı olmayan eski Hive yığınından
/// besleniyordu → Pomodoro'yla 6 saat çalışmış kullanıcı, paralı analitikte
/// "6 saat" görürken hemen yanındaki ÜCRETSİZ bu ekranda "0s 0dk" ve kırmızı
/// **F** notu görüyordu. Artık iki ekran aynı kanonik kaynaktan okur.
class WeeklyReviewStats {
  const WeeklyReviewStats({
    required this.totalMinutes,
    required this.plannedMinutes,
    required this.subjects,
  });

  final int totalMinutes;
  final int plannedMinutes;
  final List<WeeklySubjectProgress> subjects;

  /// Hiç plan girilmemişse not/oran GÖSTERİLMEZ (null) — "hedefin %0'ı"
  /// demek, hedef koymamış kullanıcıya haksız bir F notu vermekti.
  double? get completion =>
      plannedMinutes > 0 ? totalMinutes / plannedMinutes : null;
}

final weeklyReviewStatsProvider =
    FutureProvider<WeeklyReviewStats>((ref) async {
  final logSvc = ref.watch(studyLogServiceProvider);
  final plan = await ref.watch(weeklyStudyPlanProvider.future);

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final start = DateTime(today.year, today.month, today.day - (now.weekday - 1));
  final end = DateTime(start.year, start.month, start.day + 6);

  final actualByName = await logSvc.minutesByCourse(start, end);
  final courses = await ref.watch(coursesListProvider.future);
  final nameById = {for (final c in courses) c.id: c.name};

  final names = <String>{
    ...actualByName.keys,
    ...plan.keys.map((id) => nameById[id] ?? id),
  };
  final plannedByName = <String, int>{};
  plan.forEach((id, mins) {
    final name = nameById[id] ?? id;
    plannedByName[name] = (plannedByName[name] ?? 0) + mins;
  });

  final subjects = [
    for (final name in names)
      WeeklySubjectProgress(
        name: name,
        actualMinutes: actualByName[name] ?? 0,
        plannedMinutes: plannedByName[name] ?? 0,
      ),
  ]..sort((a, b) => b.actualMinutes.compareTo(a.actualMinutes));

  return WeeklyReviewStats(
    totalMinutes: actualByName.values.fold<int>(0, (s, v) => s + v),
    plannedMinutes: plannedByName.values.fold<int>(0, (s, v) => s + v),
    subjects: subjects,
  );
});
