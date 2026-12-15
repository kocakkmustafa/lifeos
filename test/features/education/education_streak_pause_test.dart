// LIFE-128 (Codex P2) — eğitim serisi duraklatmayı uygular: duraklatılmış gün
// atlanır (kırmaz, sayılmaz); bugün çalışılmadıysa dünden başlama kuralı kalır.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';

import '../../helpers/streak_prefs_fake.dart';

String _k(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  late AppDatabase db;
  final t = DateTime.now();
  final today = DateTime(t.year, t.month, t.day);
  DateTime ago(int n) => DateTime(today.year, today.month, today.day - n);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async => db.close());

  Future<int> streak({
    required List<int> studiedDaysAgo,
    List<StreakPauseRange> ranges = const [],
    String? pausedSince,
  }) async {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        streakPrefsOverride(
          enabled: true,
          pausedSince: pausedSince,
          pausedRanges: ranges,
        ),
      ],
    );
    addTearDown(container.dispose);
    final svc = container.read(studyLogServiceProvider);
    for (final n in studiedDaysAgo) {
      await svc.logStudy(
        minutes: 30,
        courseName: 'Matematik',
        createCourseIfMissing: true,
        date: ago(n),
      );
    }
    await container.read(streakPreferencesProvider.future);
    return (await container.read(
      educationRangeStatsProvider.future,
    )).streakDays;
  }

  final range = [StreakPauseRange(start: _k(ago(3)), end: _k(ago(2)))];

  test('duraklatma YOK: iki boş gün seriyi keser (2)', () async {
    expect(await streak(studiedDaysAgo: [0, 1, 4, 5]), 2);
  });

  test('duraklatma VAR: aynı veri seriyi korur (4)', () async {
    expect(await streak(studiedDaysAgo: [0, 1, 4, 5], ranges: range), 4);
  });

  test('duraklatılmış günün çalışması sayılmaz', () async {
    expect(await streak(studiedDaysAgo: [0, 1, 3, 4, 5], ranges: range), 4);
  });

  test('açık duraklatma (bugün dahil): bugünün çalışması sayılmaz', () async {
    expect(await streak(studiedDaysAgo: [0, 2, 3]), 1);
    expect(await streak(studiedDaysAgo: [0, 2, 3], pausedSince: _k(ago(1))), 2);
  });

  test('bugün çalışılmadıysa dünden başlar (duraklatma ile de)', () async {
    expect(await streak(studiedDaysAgo: [1, 4, 5], ranges: range), 3);
  });
}
