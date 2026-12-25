// LIFE-UI-04 — Sağlık ayrıntı ekranları: elle girdi yok, logolu sohbet satırı
// /chat'e gider, "tıbbi tavsiye değildir" güven metni var, yazı >= 12.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/repositories/meds_management_repository.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/presentation/screens/health_analytics_screen.dart';
import 'package:lifeos/features/health/presentation/screens/health_timeline_screen.dart';
import 'package:lifeos/features/health/presentation/screens/meds_management_screen.dart';
import 'package:lifeos/features/health/presentation/screens/nutrition_management_screen.dart';
import 'package:lifeos/features/health/presentation/screens/routine_management_screen.dart';
import 'package:lifeos/features/health/presentation/screens/stress_mind_screen.dart';
import 'package:lifeos/features/health/presentation/screens/training_management_screen.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/marker_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';

class _MedsRepo extends MedsManagementRepository {
  @override
  List<MedManagementModel> load() => [
    MedManagementModel(
      id: '1',
      name: 'Levotiroksin',
      type: 'med',
      dose: '50 mcg',
      frequency: 'daily',
      notes: '',
      isActive: true,
      createdAt: DateTime(2026, 11, 1),
      updatedAt: DateTime(2026, 11, 1),
    ),
  ];
}

Future<GoRouter> _pump(
  WidgetTester t,
  Widget screen, {
  List<Override> overrides = const [],
  Brightness brightness = Brightness.light,
}) async {
  t.view.physicalSize = const Size(402, 2600);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(body: Text('sohbet sayfası')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        theme: buildAppTheme(brightness: brightness),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
  return router;
}

void _expectCommon(WidgetTester t) {
  expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
  expect(find.byType(TextField), findsNothing);
  expect(find.byType(FloatingActionButton), findsNothing);
  expect(find.text('Bu bir tıbbi tavsiye değildir.'), findsOneWidget);
  for (final r in t.widgetList<RichText>(find.byType(RichText))) {
    final size = r.text.style?.fontSize;
    if (size != null) {
      expect(size, greaterThanOrEqualTo(12), reason: r.text.toPlainText());
    }
  }
}

final _rows = <Map<String, dynamic>>[
  {'markerId': 'glucose', 'value': 130.0, 'date': '2026-11-02T10:00:00.000'},
  {'markerId': 'hct', 'value': 42.0, 'date': '2026-07-01T10:00:00.000'},
];

void main() {
  testWidgets('kan tahlili: liste, sohbet satırı, ekle düğmesi yok', (t) async {
    await _pump(
      t,
      const BloodworkScreen(),
      overrides: [bloodworkEntriesProvider.overrideWith((ref) async => _rows)],
    );
    expect(find.text('2 değer'), findsOneWidget);
    _expectCommon(t);
  });

  testWidgets('değer ayrıntısı: sohbet satırı, giriş düğmesi yok (koyu)', (
    t,
  ) async {
    await _pump(
      t,
      const MarkerDetailScreen(markerId: 'glucose'),
      brightness: Brightness.dark,
      overrides: [bloodworkEntriesProvider.overrideWith((ref) async => _rows)],
    );
    _expectCommon(t);
    expect(find.text('Yeni değer gir'), findsNothing);
  });

  testWidgets('stres ve zihin: sayaç/kaydırıcı yok, sohbet satırı var', (
    t,
  ) async {
    await _pump(
      t,
      const StressMindScreen(),
      overrides: [moodRecordsProvider.overrideWith((ref) async => [])],
    );
    expect(find.byType(Slider), findsNothing);
    expect(find.byIcon(Icons.add_circle_outline), findsNothing);
    _expectCommon(t);
  });

  testWidgets('zaman çizelgesi: tarama hatırlatmaları + sohbet satırı', (
    t,
  ) async {
    await _pump(t, const HealthTimelineScreen());
    _expectCommon(t);
  });

  testWidgets('zaman çizelgesi: hikâye geçmişine giriş (L2-080; kapalıyken '
      'görünmez)', (t) async {
    await _pump(t, const HealthTimelineScreen());
    expect(find.byType(StoryHistoryEntry, skipOffstage: false), findsOneWidget);
    expect(find.byKey(const Key('story_history_open')), findsNothing);
  });

  testWidgets('zaman çizelgesi: gerçek kayıtlardan geçmiş bölümü', (t) async {
    await _pump(
      t,
      const HealthTimelineScreen(),
      overrides: [
        bloodTestsProvider.overrideWith(
          (ref) async => [
            BloodTestRecord(
              date: DateTime(2026, 11, 20),
              category: BloodTestCategory.lipid,
              labName: 'Test Lab',
              markers: const [],
            ),
          ],
        ),
        medicalDocumentsProvider.overrideWith((ref) async => const []),
      ],
    );
    expect(find.text('Test Lab'), findsOneWidget);
  });

  testWidgets('analiz: içgörü satırı + sohbet satırı', (t) async {
    await _pump(
      t,
      const HealthAnalyticsScreen(),
      overrides: [
        healthInsightsProvider.overrideWith(
          (ref) async => [
            HealthInsight(
              id: 'fitness_x',
              title: 'Yük artışı',
              reason: 'Son hafta yük yükseldi.',
              severity: InsightSeverity.warning,
              generatedAt: DateTime(2026, 11, 18),
            ),
          ],
        ),
      ],
    );
    expect(find.text('Yük artışı'), findsOneWidget);
    expect(find.text('Dikkat'), findsOneWidget);
    _expectCommon(t);
  });

  group('Programın: salt-okur', () {
    testWidgets('ilaçlar listelenir, form düğmesi yok', (t) async {
      await _pump(
        t,
        const MedsManagementScreen(),
        overrides: [medsManagementRepoProvider.overrideWithValue(_MedsRepo())],
      );
      expect(find.text('Levotiroksin'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
      expect(find.text('Sohbette sor'), findsOneWidget);
      _expectCommon(t);
    });

    final screens = <String, Widget>{
      'antrenman': const TrainingManagementScreen(),
      'beslenme': const NutritionManagementScreen(),
      'rutin': const RoutineManagementScreen(),
    };
    for (final e in screens.entries) {
      testWidgets('${e.key}: boş liste + sohbet satırı, ekle düğmesi yok', (
        t,
      ) async {
        await _pump(t, e.value);
        expect(find.byType(OutlinedButton), findsNothing);
        expect(find.byIcon(Icons.add), findsNothing);
        _expectCommon(t);
      });
    }
  });
}
