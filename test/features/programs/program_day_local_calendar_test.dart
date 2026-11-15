import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

// LIFE-PRG-01: the program day follows the user's LOCAL calendar day.
// Tests use only y/m/d fields and an injected clock, so they do not depend
// on the machine time zone (run under several TZ values for evidence).

const _sleep = 'seed.sleep-reset-7';

ProgramEnrollment _enr(String ymd) => ProgramEnrollment(
  id: 'x',
  programId: _sleep,
  startDate: DateTime.parse(ymd),
  status: 'active',
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('enroll writes the local calendar day', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<ProgramEnrollment> startAt(DateTime local) async {
      final repo = ProgramsRepository(db, now: () => local);
      await repo.seedDefaultsIfEmpty();
      final id = await repo.enroll(_sleep);
      return (await repo.allEnrollments()).firstWhere((e) => e.id == id);
    }

    test('00:34 local starts on day 1 the same day (TRT regression)', () async {
      final started = DateTime(2026, 11, 15, 0, 34);
      final e = await startAt(started);
      expect(
        [e.startDate.year, e.startDate.month, e.startDate.day],
        [2026, 11, 15],
      );
      expect(e.currentDayFor(7, now: started), 1);
      expect(e.currentDayFor(7, now: DateTime(2026, 11, 15, 2, 59)), 1);
      expect(e.currentDayFor(7, now: DateTime(2026, 11, 15, 23, 59)), 1);
      expect(e.currentDayFor(7, now: DateTime(2026, 11, 16, 0, 1)), 2);
    });
  });

  group('currentDayFor', () {
    test('23:59 -> 00:01 moves day 1 to day 2', () {
      final e = _enr('2026-11-14');
      expect(e.currentDayFor(7, now: DateTime(2026, 11, 14, 23, 59)), 1);
      expect(e.currentDayFor(7, now: DateTime(2026, 11, 15, 0, 1)), 2);
    });

    test('spring-forward day (23h) does not skip or repeat a day', () {
      // 2026-03-08 is the US DST start; 03-29 the UK/EU one. Calendar
      // fields only, so the result is identical in every zone.
      for (final start in ['2026-03-07', '2026-03-28']) {
        final s = DateTime.parse(start);
        final e = _enr(start);
        for (var i = 0; i < 4; i++) {
          final d = DateTime(s.year, s.month, s.day + i, 0, 30);
          expect(e.currentDayFor(30, now: d), i + 1, reason: '$start +$i');
          final late = DateTime(s.year, s.month, s.day + i, 23, 59);
          expect(e.currentDayFor(30, now: late), i + 1, reason: '$start +$i');
        }
      }
    });

    test('fall-back day (25h) does not skip or repeat a day', () {
      // 2026-11-01 US, 2026-10-25 UK/EU.
      for (final start in ['2026-10-31', '2026-10-24']) {
        final s = DateTime.parse(start);
        final e = _enr(start);
        for (var i = 0; i < 4; i++) {
          final d = DateTime(s.year, s.month, s.day + i, 0, 30);
          expect(e.currentDayFor(30, now: d), i + 1, reason: '$start +$i');
          final late = DateTime(s.year, s.month, s.day + i, 23, 59);
          expect(e.currentDayFor(30, now: late), i + 1, reason: '$start +$i');
        }
      }
    });

    test('bounds: before start -> 1, after end -> durationDays', () {
      final e = _enr('2026-11-14');
      expect(e.currentDayFor(7, now: DateTime(2026, 11, 10, 12)), 1);
      expect(e.currentDayFor(7, now: DateTime(2026, 11, 20, 23, 59)), 7);
      expect(e.currentDayFor(7, now: DateTime(2026, 11, 21, 0, 0)), 7);
      expect(e.currentDayFor(7, now: DateTime(2027, 6, 1)), 7);
    });
  });
}
