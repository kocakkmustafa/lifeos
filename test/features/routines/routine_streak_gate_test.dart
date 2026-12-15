// LIFE-130 / D5 — Rutin detayı ve Bugün rutin bölümü: seri gösterimi tercihe
// bağlı. Rutinin esnek/katı ayarı kalır; yalnız seri sayısı/ipucu gizlenir.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/routines/widgets/today_routines_section.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/streak_prefs_fake.dart';

class _Repo implements RoutineRepository {
  const _Repo(this.routine, this.logs);
  final Routine routine;
  final List<RoutineLog> logs;

  @override
  Future<Routine?> byId(String id) async => routine;

  @override
  Future<List<RoutineLog>> logsForRoutine(
    String routineId, {
    int days = 365,
  }) async => logs;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected call: ${invocation.memberName}');
}

Routine _routine() {
  final now = DateTime.now();
  return Routine(
    id: 'r1',
    moduleType: 'life',
    name: 'Sabah rutini',
    frequency: 'daily',
    frequencyType: 'daily',
    specificDays: '[]',
    critical: false,
    streakType: 'flexible',
    createdAt: now,
    updatedAt: now,
  );
}

Future<void> _pump(
  WidgetTester t,
  Widget home, {
  required bool enabled,
  List<Override> extra = const [],
}) async {
  t.view.physicalSize = const Size(402, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        streakPrefsOverride(enabled: enabled),
        ...extra,
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: home),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  final overrides = [
    routineRepositoryProvider.overrideWithValue(_Repo(_routine(), const [])),
  ];

  testWidgets('detay: tercih kapalı → seri sayısı, en uzun ve tür satırı yok', (
    t,
  ) async {
    await _pump(
      t,
      const RoutineDetailScreen(routineId: 'r1'),
      enabled: false,
      extra: overrides,
    );
    expect(find.text('day streak'), findsNothing);
    expect(find.text('Longest'), findsNothing);
    expect(find.text('Gentle streak'), findsNothing);
    expect(find.text('Strict streak'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('detay: tercih açık → seri başlığı ve en uzun var', (t) async {
    await _pump(
      t,
      const RoutineDetailScreen(routineId: 'r1'),
      enabled: true,
      extra: overrides,
    );
    expect(find.text('day streak'), findsOneWidget);
    expect(find.text('Longest'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  final todayExtra = [
    activeRoutinesProvider.overrideWith((_) async => [_routine()]),
  ];

  testWidgets('Bugün bölümü: tercih kapalı → esnek-seri ipucu yok', (t) async {
    await _pump(
      t,
      const TodayRoutinesSection(),
      enabled: false,
      extra: todayExtra,
    );
    expect(find.text('Sabah rutini'), findsOneWidget);
    expect(find.byIcon(Icons.spa), findsNothing);
  });

  testWidgets('Bugün bölümü: tercih açık → esnek-seri ipucu var', (t) async {
    await _pump(
      t,
      const TodayRoutinesSection(),
      enabled: true,
      extra: todayExtra,
    );
    expect(find.byIcon(Icons.spa), findsOneWidget);
  });
}
