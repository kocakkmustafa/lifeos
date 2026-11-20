// LIFE-UI-04 ortak test yardımcıları: bellek içi kayıt deposu, yönlendirici
// ve en küçük yazı boyutu denetimi. Yalnız test/features/ui04 içinde kullanılır.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class MemoryEntries extends DailyEntryRepository {
  final records = <DailyEntry>[];

  @override
  bool get isReady => true;

  @override
  List<DailyEntry> listEntriesByDate(
    DateTime date, {
    String module = 'health',
  }) => records
      .where(
        (e) =>
            e.dateBucket == DateTime(date.year, date.month, date.day) &&
            e.module == module,
      )
      .toList();

  @override
  List<DailyEntry> listEntriesByDateRange(
    DateTime start,
    DateTime end,
    String trackerType,
  ) => records.where((e) => e.trackerType == trackerType).toList();

  @override
  Future<DailyEntry> addEntry(DailyEntry entry) async {
    records.add(entry);
    return entry;
  }
}

final ui04Today = DateTime(2026, 11, 18);

/// Ekranı iki duraklı bir yönlendiriciyle (`/` ve `/chat`) çizer.
Future<List<String>> pumpUi04(
  WidgetTester tester,
  Widget screen, {
  required MemoryEntries repo,
  String language = 'tr',
  double width = 390,
  double scale = 1,
  Brightness brightness = Brightness.light,
  Map<DateTime, double> aiSleep = const {},
}) async {
  tester.view.physicalSize = Size(width, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final pushed = <String>[];
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      GoRoute(
        path: '/chat',
        builder: (_, _) {
          pushed.add('/chat');
          return const Scaffold(body: Text('chat-page'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dailyEntryRepositoryProvider.overrideWithValue(repo),
        todayDateProvider.overrideWith((ref) => ui04Today),
        hydrationGoalMlProvider.overrideWith((ref) => 2500),
        // Gercek AppDatabase acilmasin: sohbet uykusu parametreyle verilir.
        aiSleepMinutesProvider.overrideWith((ref) async => aiSleep),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return pushed;
}

/// Ekrandaki tüm yazıların ölçeklenmemiş boyutu en az 12 olmalı.
void expectMinFont(WidgetTester tester, {double min = 12}) {
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final size = p.text.style?.fontSize;
    if (size != null && p.text.toPlainText().trim().isNotEmpty) {
      expect(size, greaterThanOrEqualTo(min), reason: p.text.toPlainText());
    }
  }
}

/// Eski tek-gece kayıtları: son [n] geceye [minutes] dakika uyku.
void seedSleep(MemoryEntries repo, {int nights = 7, double minutes = 432}) {
  for (var i = 0; i < nights; i++) {
    final d = ui04Today.subtract(Duration(days: i));
    repo.records.addAll([
      DailyEntry(
        date: d,
        trackerType: TrackerTypes.sleepTstMin,
        value: minutes - i * 10,
        unit: 'min',
      ),
      DailyEntry(
        date: d,
        trackerType: TrackerTypes.sleepTibMin,
        value: minutes + 30,
        unit: 'min',
      ),
      DailyEntry(
        date: d,
        trackerType: TrackerTypes.sleepSePct,
        value: 90,
        unit: '%',
      ),
    ]);
  }
}
