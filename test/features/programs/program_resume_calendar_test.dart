import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

// LIFE-PRG-02: pause/resume shifts startDate by whole LOCAL calendar days.
// Only y/m/d fields and an injected clock are used, so the tests do not
// depend on the machine time zone (run under several TZ values).

const _sleep = 'seed.sleep-reset-7';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  String ymd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Enroll at [startAt], pause at [pauseAt], resume at [resumeAt]; returns
  /// the enrollment as stored after resume plus the one before pausing.
  Future<(ProgramEnrollment, ProgramEnrollment)> run(
    DateTime startAt,
    DateTime pauseAt,
    DateTime resumeAt,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    var clock = startAt;
    final repo = ProgramsRepository(db, now: () => clock);
    await repo.seedDefaultsIfEmpty();
    final id = await repo.enroll(_sleep);
    Future<ProgramEnrollment> get() async =>
        (await repo.allEnrollments()).firstWhere((e) => e.id == id);
    final before = await get();
    clock = pauseAt;
    await repo.pauseEnrollment(id);
    clock = resumeAt;
    await repo.resumeEnrollment(id);
    final after = await get();
    expect(after.status, 'active');
    return (before, after);
  }

  test(
    '3 days paused: startDate +3 calendar days, program day unchanged',
    () async {
      final (before, after) = await run(
        DateTime(2026, 11, 10, 9),
        DateTime(2026, 11, 12, 18),
        DateTime(2026, 11, 15, 8),
      );
      expect(ymd(before.startDate), '2026-11-10');
      expect(ymd(after.startDate), '2026-11-13');
      expect(before.currentDayFor(7, now: DateTime(2026, 11, 12, 18)), 3);
      expect(after.currentDayFor(7, now: DateTime(2026, 11, 15, 8)), 3);
    },
  );

  test('spring-forward days (US 03-08, UK/EU 03-29): no drift', () async {
    for (final d in [(2026, 3, 7), (2026, 3, 28)]) {
      final (y, m, day) = d;
      final (_, after) = await run(
        DateTime(y, m, day, 12),
        DateTime(y, m, day, 12),
        DateTime(y, m, day + 2, 12),
      );
      expect(ymd(after.startDate), ymd(DateTime(y, m, day + 2)), reason: '$d');
    }
  });

  test('spring-forward: late-evening pause to early-morning resume', () async {
    final (_, after) = await run(
      DateTime(2026, 3, 7, 12),
      DateTime(2026, 3, 7, 23, 59),
      DateTime(2026, 3, 9, 0, 1),
    );
    expect(ymd(after.startDate), '2026-03-09');
  });

  test('fall-back days (US 11-01, UK/EU 10-25): no drift', () async {
    for (final d in [(2026, 10, 31), (2026, 10, 24)]) {
      final (y, m, day) = d;
      final (_, after) = await run(
        DateTime(y, m, day, 12),
        DateTime(y, m, day, 12),
        DateTime(y, m, day + 2, 12),
      );
      expect(ymd(after.startDate), ymd(DateTime(y, m, day + 2)), reason: '$d');
    }
  });

  test('fall-back: 00:30 pause to 23:30 resume two days later', () async {
    final (_, after) = await run(
      DateTime(2026, 10, 31, 12),
      DateTime(2026, 10, 31, 0, 30),
      DateTime(2026, 11, 2, 23, 30),
    );
    expect(ymd(after.startDate), '2026-11-02');
  });

  test('same-day pause and resume: n = 0, startDate unchanged', () async {
    final (before, after) = await run(
      DateTime(2026, 11, 14, 8),
      DateTime(2026, 11, 14, 9),
      DateTime(2026, 11, 14, 23, 59),
    );
    expect(ymd(after.startDate), ymd(before.startDate));
  });

  test('midnight boundary 23:59 -> 00:01: n = 1', () async {
    final (before, after) = await run(
      DateTime(2026, 11, 14, 8),
      DateTime(2026, 11, 14, 23, 59),
      DateTime(2026, 11, 15, 0, 1),
    );
    expect(ymd(before.startDate), '2026-11-14');
    expect(ymd(after.startDate), '2026-11-15');
  });
}
