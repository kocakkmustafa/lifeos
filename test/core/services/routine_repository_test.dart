// v2 L9.2 mühür fix (P1) — iki şeyi kilitler:
//   1) `countCompletedOn` DISTINCT davranışı: `markCompleted` idempotent
//      DEĞİLDİR (her çağrı taze bir UUID'li log satırı ekler), bu yüzden
//      aynı rutin+güne iki kez tamamlama düşse bile widget özeti "1"
//      görmeli, "2" değil. `markSkipped` satırları da sayıma hiç girmemeli.
//   2) `onMutated` merkezî kancası: create/complete/skip/soft-delete her
//      mutasyondan sonra tetiklenir (composition root bunu widget
//      güncellemesine bağlar — bkz. lib/app/di/home_widget_providers.dart).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async => db.close());

  group('countCompletedOn', () {
    test(
      'aynı rutine aynı günde İKİ markCompleted → DISTINCT sayılır (1)',
      () async {
        final repo = RoutineRepository(db);
        final id = await repo.createCustom(
          name: 'Meditasyon',
          moduleType: 'life',
          frequency: 'Her gün',
        );
        final day = DateTime(2026, 7, 24);

        await repo.markCompleted(id, day);
        await repo.markCompleted(id, day); // ikinci çağrı — YENİ satır ekler

        expect(await repo.countCompletedOn(day), 1);
      },
    );

    test('markSkipped satırı tamamlanan sayısına girmez', () async {
      final repo = RoutineRepository(db);
      final id = await repo.createCustom(
        name: 'Koşu',
        moduleType: 'health',
        frequency: 'Her gün',
      );
      final day = DateTime(2026, 7, 24);

      await repo.markSkipped(id, day);

      expect(await repo.countCompletedOn(day), 0);
    });

    test('iki farklı rutin aynı gün tamamlarsa 2 sayılır', () async {
      final repo = RoutineRepository(db);
      final a = await repo.createCustom(
        name: 'A',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final b = await repo.createCustom(
        name: 'B',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final day = DateTime(2026, 7, 24);

      await repo.markCompleted(a, day);
      await repo.markCompleted(b, day);

      expect(await repo.countCompletedOn(day), 2);
    });
  });

  group('onMutated kancası (mühür fix P1)', () {
    test('markCompleted onMutated\'ı tetikler', () async {
      var calls = 0;
      final repo = RoutineRepository(db, onMutated: () => calls++);
      final id = await repo.createCustom(
        name: 'Meditasyon',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final afterCreate = calls; // createCustom da tetikler

      await repo.markCompleted(id, DateTime.now());

      expect(afterCreate, greaterThan(0));
      expect(calls, greaterThan(afterCreate));
    });

    test('markSkipped onMutated\'ı tetikler', () async {
      var calls = 0;
      final repo = RoutineRepository(db, onMutated: () => calls++);
      final id = await repo.createCustom(
        name: 'Koşu',
        moduleType: 'health',
        frequency: 'Her gün',
      );
      final afterCreate = calls;

      await repo.markSkipped(id, DateTime.now());

      expect(calls, greaterThan(afterCreate));
    });

    test('softDelete onMutated\'ı tetikler', () async {
      var calls = 0;
      final repo = RoutineRepository(db, onMutated: () => calls++);
      final id = await repo.createCustom(
        name: 'Yoga',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final afterCreate = calls;

      await repo.softDelete(id);

      expect(calls, greaterThan(afterCreate));
    });

    test('onMutated verilmediğinde (null) hiçbir mutasyon patlamaz', () async {
      final repo = RoutineRepository(db); // onMutated yok
      final id = await repo.createCustom(
        name: 'X',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      await repo.markCompleted(id, DateTime.now());
      await repo.markSkipped(id, DateTime.now());
      await repo.softDelete(id);
      // Hiçbiri exception fırlatmadı — expect'e gerek yok, akış buraya
      // ulaştıysa test geçer.
    });
  });
}
