import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/onboarding_recommender.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';

void main() {
  late AppDatabase db;
  late ProgramsRepository programs;
  late RoutineRepository routines;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    programs = ProgramsRepository(db);
    routines = RoutineRepository(db);
    await programs.seedDefaultsIfEmpty();
  });
  tearDown(() async => db.close());
  Future<int> activate(int day) => programs.activateSuggestedTemplates(
    programId: 'seed.habit-formation-66',
    dayNumber: day,
    routineRepository: routines,
  );
  test(
    'same day retry and later repeated template do not duplicate active routines',
    () async {
      expect(await activate(22), 1);
      final original = (await db.select(db.routines).get()).single;
      await db.customStatement('UPDATE routines SET name=? WHERE id=?', [
        'SYNTHETIC_USER_EDIT',
        original.id,
      ]);
      expect(await activate(22), 0);
      expect(await activate(66), 0);
      final after = (await db.select(db.routines).get()).single;
      expect(after.id, original.id);
      expect(after.name, 'SYNTHETIC_USER_EDIT');
    },
  );
  test('concurrent program activations create one routine', () async {
    expect(
      (await Future.wait(
        List.generate(4, (_) => activate(1)),
      )).fold(0, (a, b) => a + b),
      1,
    );
    expect(await db.select(db.routines).get(), hasLength(1));
  });
  test('concurrent enrollment retries return same active enrollment', () async {
    final ids = await Future.wait(
      List.generate(4, (_) => programs.enroll('seed.habit-formation-66')),
    );
    expect(ids.toSet(), hasLength(1));
    expect(await programs.activeEnrollments(), hasLength(1));
    await programs.abandonEnrollment(ids.first);
    expect(await programs.enroll('seed.habit-formation-66'), isNot(ids.first));
    expect(await programs.allEnrollments(), hasLength(2));
  });
  test(
    'every rule-based focus/budget resolves to actual catalogue records offline',
    () async {
      const recommender = OnboardingRecommender();
      for (final focus in OnboardingFocus.values) {
        for (final minutes in [5, 15, 25, 45]) {
          for (final structured in [true, false]) {
            final result = recommender.recommend(
              focus: focus,
              minutesPerDay: minutes,
              prefersStructure: structured,
            );
            for (final id in result.templateIds) {
              expect(
                TemplateRegistry.byId(id),
                isNotNull,
                reason: '$focus $minutes $id',
              );
            }
            if (result.programId != null) {
              expect(await programs.programById(result.programId!), isNotNull);
            }
          }
        }
      }
    },
  );
  test(
    'automatic retries preserve explicit copies and allow reuse after deletion',
    () async {
      final template = TemplateRegistry.byId('tiny_habits')!;
      final first = await routines.createFromTemplate(template);
      final second = await routines.createFromTemplate(template);
      expect(first, isNot(second));
      expect(await routines.ensureFromTemplate(template), isFalse);
      await routines.softDelete(first);
      await routines.softDelete(second);
      expect(await routines.ensureFromTemplate(template), isTrue);
      expect(await routines.ensureFromTemplate(template), isFalse);
      final active = await (db.select(
        db.routines,
      )..where((r) => r.deletedAt.isNull())).get();
      expect(active, hasLength(1));
    },
  );
  test(
    'partial recommendation retry creates missing templates and emits committed mutations once',
    () async {
      var mutations = 0;
      final repository = RoutineRepository(db, onMutated: () => mutations++);
      final first = TemplateRegistry.byId('tiny_habits')!;
      final second = TemplateRegistry.byId('atomic_habits')!;
      expect(await repository.ensureFromTemplate(first), isTrue);
      // Synthetic interruption before the second insert, then the same batch retry.
      expect(await repository.ensureFromTemplate(first), isFalse);
      expect(await repository.ensureFromTemplate(second), isTrue);
      expect(mutations, 2);
      expect(await db.select(db.routines).get(), hasLength(2));
    },
  );
  test(
    'explicit restart creates fresh progress while preserving completed history',
    () async {
      const program = 'seed.sleep-reset-7';
      final old = await programs.enroll(program);
      for (var day = 1; day <= 7; day++) {
        await programs.markDayCompleted(old, day);
      }
      expect(
        (await programs.activeEnrollments()).single.completedDays,
        hasLength(7),
      );
      final freshId = await programs.restart(program);
      expect(freshId, isNot(old));
      final fresh = (await programs.activeEnrollments()).single;
      expect(fresh.id, freshId);
      expect(fresh.completedDays, isEmpty);
      final history = (await programs.allEnrollments()).singleWhere(
        (e) => e.id == old,
      );
      expect(history.completedDays, hasLength(7));
      expect(history.status, 'completed');
      expect(await programs.enroll(program), freshId);
    },
  );
}
