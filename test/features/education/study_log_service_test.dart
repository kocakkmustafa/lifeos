// DEFTER L-028 / L-030 / L-040 sözleşmesi: çalışma süresi GERÇEKTEN yazılır,
// gerçek kayıttan okunur, sessizce kaybolmaz.
//
// L-040 (bu oturumda kanıtlandı): `ai_entry_apply_service` çalışma logunu
// `courseId: action.courseName` ile yazıyordu — kurs ADI, FK'lı ID kolonuna.
// `PRAGMA foreign_keys = ON` açık olduğu için insert 787 ile patlıyor, çağıran
// da `catch (_) {}` ile yutuyordu: AI ile girilen HER çalışma kaydı %100
// kayboluyordu. Aşağıdaki ilk test o FK'yı doğrudan sınar.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';

void main() {
  late AppDatabase db;
  late StudyLogService svc;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    svc = StudyLogService(db);
  });

  tearDown(() => db.close());

  Future<String> addCourse(String name) async {
    final now = DateTime.now().toUtc();
    final id = 'course-${name.toLowerCase()}';
    await db
        .into(db.courses)
        .insert(
          CoursesCompanion.insert(
            id: id,
            name: name,
            type: 'self_study',
            startDate: '2026-07-01',
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  test(
    'FK gerçek: var olmayan kursa ham insert REDDEDİLİR (L-040 kökü)',
    () async {
      expect(
        () => db
            .into(db.studyDailyLogs)
            .insert(
              StudyDailyLogsCompanion.insert(
                id: 'x',
                date: '2026-07-25',
                courseId: 'general', // eski kodun yazdığı değer
                minutesStudied: 60,
                completed: true,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            ),
        throwsA(anything),
        reason: 'eski yol bu yüzden sessizce kayboluyordu',
      );
    },
  );

  test('kurs ADI id\'ye çözülür (büyük/küçük harf duyarsız)', () async {
    final id = await addCourse('Matematik');
    expect(await svc.resolveCourseId('matematik'), id);
    // Dart'ın basit Unicode eşlemesi 'İ' → 'i' verir, bu yüzden Türkçe
    // büyük harfle yazan kullanıcı da aynı kursa düşer (istenen davranış).
    expect(await svc.resolveCourseId('  MATEMATİK '), id);
    expect(await svc.resolveCourseId('Fizik'), isNull);
  });

  test('kurs yoksa KULLANICININ kelimeleriyle oluşturulur', () async {
    final id = await svc.resolveCourseId('Osmanlıca', createIfMissing: true);
    expect(id, isNotNull);
    final course = await (db.select(
      db.courses,
    )..where((t) => t.id.equals(id!))).getSingle();
    expect(
      course.name,
      'Osmanlıca',
      reason: 'çeviri/uydurma isim yok → dil sızıntısı yok',
    );
  });

  test('logStudy yazar; hedef çözülemezse YAZMAZ ve false döner', () async {
    final id = await addCourse('Tarih');
    expect(await svc.logStudy(minutes: 25, courseId: id), isTrue);
    expect(
      await svc.logStudy(minutes: 25, courseName: 'Yok Böyle Bir Şey'),
      isFalse,
      reason: 'sessiz yutma yok — çağıran durumu bilmeli',
    );
    expect(await svc.logStudy(minutes: 0, courseId: id), isFalse);

    final logs = await svc.logsBetween(DateTime.now(), DateTime.now());
    expect(logs.length, 1);
    expect(logs.single.minutesStudied, 25);
  });

  test('geçersiz courseId sessizce kabul edilmez, ada düşülür', () async {
    final id = await addCourse('Kimya');
    final ok = await svc.logStudy(
      minutes: 30,
      courseId: 'silinmis-id',
      courseName: 'Kimya',
    );
    expect(ok, isTrue);
    final logs = await svc.logsBetween(DateTime.now(), DateTime.now());
    expect(logs.single.courseId, id);
  });

  test('minutesByDay + minutesByCourse gerçek toplamları verir', () async {
    final mat = await addCourse('Matematik');
    final fiz = await addCourse('Fizik');
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    await svc.logStudy(minutes: 50, courseId: mat, date: today);
    await svc.logStudy(minutes: 25, courseId: fiz, date: today);
    await svc.logStudy(minutes: 40, courseId: mat, date: yesterday);

    final byDay = await svc.minutesByDay(yesterday, today);
    expect(byDay[StudyLogService.dayKey(today)], 75);
    expect(byDay[StudyLogService.dayKey(yesterday)], 40);

    final byCourse = await svc.minutesByCourse(yesterday, today);
    expect(byCourse['Matematik'], 90);
    expect(byCourse['Fizik'], 25);
  });

  group('haftalık plan (L-028b)', () {
    test('kaydedilir ve geri okunur', () async {
      final plan = StudyPlanService(db);
      final mat = await addCourse('Matematik');

      expect(await plan.loadWeeklyPlan(), isEmpty);
      final written = await plan.saveWeeklyPlan({mat: 300});
      expect(written, 1);
      expect(await plan.loadWeeklyPlan(), {mat: 300});
    });

    test('0 dakika plandan çıkarılır, var olmayan kurs atlanır', () async {
      final plan = StudyPlanService(db);
      final mat = await addCourse('Matematik');
      await plan.saveWeeklyPlan({mat: 300});

      await plan.saveWeeklyPlan({mat: 0, 'hayali-kurs': 120});
      expect(await plan.loadWeeklyPlan(), isEmpty);
    });

    test('yeniden kaydetmek satırı çoğaltmaz (güncelleme)', () async {
      final plan = StudyPlanService(db);
      final mat = await addCourse('Matematik');
      await plan.saveWeeklyPlan({mat: 300});
      await plan.saveWeeklyPlan({mat: 420});

      final rows = await db.select(db.studyPrograms).get();
      expect(rows.length, 1);
      expect(await plan.loadWeeklyPlan(), {mat: 420});
    });
  });
}
