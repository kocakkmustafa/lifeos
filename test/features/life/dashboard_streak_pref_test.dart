// LIFE-128 / D5 (Codex P2) — Yaşam ana serisi "Serileri göster" tercihine
// bağlı: kapalıyken seri metni yok, açıkken var; duraklatma ayarlıyken de
// hatasız çizilir.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/features/finance/domain/providers/money_days_provider.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';

import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/streak_prefs_fake.dart';

class _Habits extends HabitNotifier {
  @override
  HabitState build() {
    final h = Habit(name: 'Su iç');
    return HabitState(
      isLoading: false,
      habits: [h],
      todayStatus: {h.id: true},
      stats: {h.id: HabitStats(habit: h, currentStreak: 3)},
    );
  }
}

final _date = DateTime(2026, 11, 18);

Future<void> _pump(
  WidgetTester t, {
  required bool enabled,
  String? pausedSince,
}) async {
  t.view.physicalSize = const Size(402, 1800);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        // The entries of this test stand in the day's box.
        moneyDaysProvider.overrideWith((ref) async => (days: null)),
        streakPrefsOverride(enabled: enabled, pausedSince: pausedSince),
        todayDateProvider.overrideWith((ref) => _date),
        habitProvider.overrideWith(_Habits.new),
        alignmentScoreProvider(_date).overrideWithValue(
          const AlignmentResult(
            score: null,
            educationScore: 0,
            healthScore: 0,
            financeScore: 0,
            lifeCenterScore: 0,
            sleepScore: 0,
            suggestion: '',
            countedDomains: 0,
          ),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LifeDashboardScreen(),
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  testWidgets('tercih kapalı → seri altyazısı yok', (t) async {
    await _pump(t, enabled: false);
    // Kart çizildi (boş ekran testi geçirmesin), yalnız seri altyazısı yok.
    final l10n = AppLocalizations.of(
      t.element(find.byType(LifeDashboardScreen)),
    )!;
    expect(find.text(l10n.lifeHeroAlignmentThisMonth), findsOneWidget);
    expect(find.textContaining('streak'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('tercih açık → seri altyazısı var', (t) async {
    await _pump(t, enabled: true);
    final l10n = AppLocalizations.of(
      t.element(find.byType(LifeDashboardScreen)),
    )!;
    expect(find.text(l10n.lifeDashboardGoalsStreak(1, 0)), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  // YENİ-63: altyazı GÜNCEL seriyi gösterir, en uzunu değil. Veri: geçmişte
  // 5 günlük seri (11..7 gün önce), kırılma, son 2 gün (dün + bugün).
  testWidgets('altyazı güncel seriyi gösterir, en uzunu değil', (t) async {
    final tempDir = await t.runAsync(
      () => Directory.systemTemp.createTemp('lifeos_dash_streak_'),
    );
    addTearDown(() async {
      await t.runAsync(() async {
        await Hive.deleteFromDisk();
        await tempDir!.delete(recursive: true);
      });
    });
    await t.runAsync(() async {
      await HiveService.initForTesting(tempDir!.path);
      final provider = JournalProvider();
      final now = DateTime.now();
      for (final n in [11, 10, 9, 8, 7, 1, 0]) {
        final ok = await provider.addEntry(
          JournalEntry.create(
            date: DateTime(now.year, now.month, now.day - n, 12),
            title: 'g$n',
            content: 'seri verisi',
          ),
        );
        expect(ok, isTrue);
      }
      provider.dispose();
    });
    // Ön koşul: motor iki değeri gerçekten ayrıştırıyor.
    final r = StreakService.computeOverallStreak(softGap: true);
    expect(r.currentStreak, 2);
    expect(r.longestStreak, 5);

    await _pump(t, enabled: true);
    final l10n = AppLocalizations.of(
      t.element(find.byType(LifeDashboardScreen)),
    )!;
    expect(find.text(l10n.lifeDashboardGoalsStreak(1, 2)), findsOneWidget);
    expect(find.text(l10n.lifeDashboardGoalsStreak(1, 5)), findsNothing);
    expect(t.takeException(), isNull);
  });

  // Motor çağrısı statik; duraklatma/softGap değerlerinin motora geçtiği
  // gözlenebilir bir değer farkı üretmiyor (testte seri verisi yok → 0).
  // Bu yüzden yalnız: duraklatma ayarlıyken altyazı görünür ve hata yok.
  testWidgets('tercih açık + duraklatılmış → altyazı görünür, hata yok', (
    t,
  ) async {
    await _pump(t, enabled: true, pausedSince: '2026-11-10');
    expect(find.textContaining('streak'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  // L2-087 (YENİ-71): the card's number is the streak of days with records,
  // not a habit streak. The habit here has its own streak of 3 and no record
  // exists, so the card says 0 and names the records, never the habit's 3.
  testWidgets('the general streak is not shown as a habit streak', (t) async {
    await _pump(t, enabled: true);
    final l10n = AppLocalizations.of(
      t.element(find.byType(LifeDashboardScreen)),
    )!;
    final caption = l10n.lifeDashboardGoalsStreak(1, 0);
    expect(find.text(caption), findsOneWidget);
    expect(find.text(l10n.lifeDashboardGoalsStreak(1, 3)), findsNothing);
    expect(caption, contains('logging streak'));
    expect(t.takeException(), isNull);
  });
}
