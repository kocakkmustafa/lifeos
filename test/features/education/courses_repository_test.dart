// v2 L8.2 — Kurs repository sözleşmesi: CRUD, soft-delete, createdAt koruma.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = CoursesRepository(db);
  });
  tearDown(() async => db.close());

  test('upsertCourse + getCourses temel CRUD', () async {
    final id = await repo.upsertCourse(
      name: 'Flutter Bootcamp',
      type: 'online',
      platform: 'Udemy',
      startDate: '2026-01-01',
    );

    final all = await repo.getCourses();
    expect(all, hasLength(1));
    expect(all.single.id, id);
    expect(all.single.name, 'Flutter Bootcamp');
    expect(all.single.platform, 'Udemy');
    expect(all.single.progressPct, 0.0);

    final single = await repo.getCourse(id);
    expect(single, isNotNull);
    expect(single!.type, 'online');
  });

  test('upsertCourse güncellemede createdAt EZİLMEZ', () async {
    final id = await repo.upsertCourse(
      name: 'Lineer Cebir',
      type: 'school',
      startDate: '2026-01-01',
    );
    final first = await repo.getCourse(id);
    expect(first, isNotNull);

    await repo.upsertCourse(
      id: id,
      name: 'Lineer Cebir II',
      type: 'school',
      startDate: '2026-01-01',
      progressPct: 45,
    );
    final second = await repo.getCourse(id);

    expect(second, isNotNull);
    expect(second!.name, 'Lineer Cebir II');
    expect(second.progressPct, 45.0);
    expect(second.createdAt, first!.createdAt);
  });

  test('softDeleteCourse kaydı listeden düşürür', () async {
    final id = await repo.upsertCourse(
      name: 'Atomic Habits',
      type: 'book',
      startDate: '2026-01-01',
    );

    await repo.softDeleteCourse(id);

    expect(await repo.getCourse(id), isNull);
    expect(await repo.getCourses(), isEmpty);
  });

  test(
    'certificateUrl ve endDate opsiyonel alanlar doğru kaydedilir',
    () async {
      final id = await repo.upsertCourse(
        name: 'AWS Sertifikası',
        type: 'online',
        startDate: '2026-01-01',
        endDate: '2026-03-01',
        progressPct: 100,
        certificateUrl: 'https://example.com/cert/123',
      );

      final course = await repo.getCourse(id);
      expect(course!.endDate, '2026-03-01');
      expect(course.progressPct, 100.0);
      expect(course.certificateUrl, 'https://example.com/cert/123');
    },
  );
}
