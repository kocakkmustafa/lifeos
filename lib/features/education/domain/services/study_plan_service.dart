import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';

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
    final rows = await (_db.select(_db.studyPrograms)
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
    final courses = await (_db.select(_db.courses)
          ..where((t) => t.deletedAt.isNull()))
        .get();
    final validIds = {for (final c in courses) c.id};
    final existing = await (_db.select(_db.studyPrograms)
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
          await (_db.update(_db.studyPrograms)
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

final studyPlanServiceProvider = Provider<StudyPlanService>(
  (ref) => StudyPlanService(ref.watch(appDatabaseProvider)),
);

/// Kayıtlı haftalık plan (kurs id → dakika) — ekran açılışında okunur.
final weeklyStudyPlanProvider = FutureProvider<Map<String, int>>(
  (ref) => ref.watch(studyPlanServiceProvider).loadWeeklyPlan(),
);
