// DEFTER L-040 sözleşmesi: AI ile girilen çalışma kaydı GERÇEKTEN yazılmalı.
//
// Eski kod `courseId: action.courseName ?? 'general'` yazıyordu — kurs ADI,
// FK'lı ID kolonuna. `PRAGMA foreign_keys = ON` açık olduğu için insert
// `FOREIGN KEY constraint failed (787)` veriyor, `apply()`'ın `catch (_) {}`
// bloğu da yutuyordu: "2 saat matematik çalıştım" diyen kullanıcının kaydı
// %100 kayboluyordu ve eğitim analitiği bu yüzden de hiç dolmuyordu.
//
// L-033 dersi: bu kapı, düzeltmeyi geri alarak (eski insert'e dönerek)
// sınandı — eklendiği gün kırıldığı doğrulandı.
import '../../helpers/ai_answer_confirmed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

void main() {
  late AppDatabase db;
  late AiEntryApplyService svc;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    svc = AiEntryApplyService(db);
  });

  tearDown(() => db.close());

  AiParseResult study({String? courseName, int minutes = 120}) => AiParseResult(
    confidence: 0.9,
    actions: [
      AiAction(
        type: 'education_log',
        date: '2026-07-25',
        data: {
          'type': 'education_log',
          'date': '2026-07-25',
          'minutes_studied': minutes,
          'course_name': ?courseName,
        },
      ),
    ],
  );

  test('konu adıyla gelen çalışma kaydı GERÇEKTEN kalıcı yazılır', () async {
    final applied = await svc.applyConfirmed(study(courseName: 'Matematik'));

    expect(applied, 1, reason: 'sayaç yalnız gerçekten yazılanı saymalı');
    final logs = await db.select(db.studyDailyLogs).get();
    expect(logs.length, 1);
    expect(logs.single.minutesStudied, 120);
    expect(logs.single.date, '2026-07-25');

    // Kurs kullanıcının kendi kelimeleriyle açılmış olmalı (uydurma/çeviri ad yok).
    final courses = await db.select(db.courses).get();
    expect(courses.single.name, 'Matematik');
    expect(logs.single.courseId, courses.single.id);
  });

  test('aynı konu ikinci kez → yeni kurs AÇILMAZ, aynısına yazılır', () async {
    await svc.applyConfirmed(study(courseName: 'Matematik'));
    await svc.applyConfirmed(study(courseName: 'matematik', minutes: 45));

    final courses = await db.select(db.courses).get();
    expect(courses.length, 1, reason: 'ad eşleşmesi harf duyarsız');
    final logs = await db.select(db.studyDailyLogs).get();
    expect(logs.length, 2);
    expect(logs.map((l) => l.courseId).toSet().length, 1);
  });

  test(
    'konu adı YOKSA sessizce "oldu" denmez (uygulanmamış sayılır)',
    () async {
      final applied = await svc.applyConfirmed(study());

      expect(applied, 0, reason: 'yazılamayan kayıt uygulanmış sayılamaz');
      expect(await db.select(db.studyDailyLogs).get(), isEmpty);
      expect(
        await db.select(db.courses).get(),
        isEmpty,
        reason: 'adsız istekten uydurma kurs üretilmez',
      );
    },
  );
}
