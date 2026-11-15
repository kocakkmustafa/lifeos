// LIFE-QA-06 — NowCard kart seçimi + oturum içi Ertele/Yarın/Bugün değil.
// Saat clockProvider ile sabitlenir; kalıcılık yoktur (spec: dark pattern yok).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/today/widgets/now_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// 2026-11-17 Salı (sıradan gün), 2026-11-16 Pazartesi, 2026-11-01 Pazar (ay başı).
const _evening = 'Bugünü 5 dakika anlat.';
const _freshWeek = 'Yeni hafta — küçük bir şeye başlamak için iyi bir an.';
const _freshMonth = 'Yeni ay — küçük bir şeye başlamak için iyi bir an.';
const _moodTitle = 'BUGÜN NASILSIN?';
const _allDone = 'Bugün tamam — sadece nabzı izle.';

Routine _routine(String id, String name, {String? reminder}) {
  final t = DateTime(2026, 11, 1);
  return Routine(
    id: id,
    moduleType: 'health',
    name: name,
    frequency: 'daily',
    frequencyType: 'daily',
    specificDays: '',
    critical: false,
    streakType: 'strict',
    metadataJson: reminder == null ? '{}' : '{"reminderTime":"$reminder"}',
    createdAt: t,
    updatedAt: t,
  );
}

MoodBrainController _moodController() => MoodBrainController(
  BrainService(
    repo: InMemoryBrainRepository(),
    index: InMemorySemanticIndex(),
    ai: const LocalAiServiceStub(),
  ),
);

Widget _app({
  required DateTime now,
  List<Routine> routines = const [],
  bool aiAvailable = true,
  bool moodLogged = true,
  Key? cardKey,
}) {
  final overrides = <Override>[
    clockProvider.overrideWithValue(FixedClock(now)),
    activeRoutinesProvider.overrideWith((_) async => routines),
    aiAvailableProvider.overrideWith((_) async => aiAvailable),
    moodTodayProvider.overrideWith(
      (_) async => moodLogged ? MoodEntry(mood: 3, energy: 3, date: now) : null,
    ),
    moodBrainControllerProvider.overrideWithValue(_moodController()),
  ];
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: NowCard(key: cardKey, coachLine: ''),
        ),
      ),
    ),
  );
}

Future<void> _show(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  // Future provider'ların çözülmesi için sınırlı kare; zaman aşımı riski yok.
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('kart seçimi', () {
    testWidgets('akşam (>=21, AI açık) → Z-Raporu kartı', (tester) async {
      await _show(tester, _app(now: DateTime(2026, 11, 17, 21, 30)));
      expect(find.text(_evening), findsOneWidget);
      expect(find.text('Yarın'), findsOneWidget);
    });

    testWidgets('akşam kartı AI kapalıyken gösterilmez', (tester) async {
      await _show(
        tester,
        _app(now: DateTime(2026, 11, 17, 21, 30), aiAvailable: false),
      );
      expect(find.text(_evening), findsNothing);
      expect(find.text(_allDone), findsOneWidget);
    });

    testWidgets('Pazartesi sabahı → fresh-start (hafta)', (tester) async {
      await _show(tester, _app(now: DateTime(2026, 11, 16, 9)));
      expect(find.text(_freshWeek), findsOneWidget);
      expect(find.text('Bugün değil'), findsOneWidget);
    });

    testWidgets('ayın 1\'i sabahı → fresh-start (ay)', (tester) async {
      await _show(tester, _app(now: DateTime(2026, 11, 1, 9)));
      expect(find.text(_freshMonth), findsOneWidget);
    });

    testWidgets('fresh-start yalnız sabah (12:00 sonrası yok)', (tester) async {
      await _show(tester, _app(now: DateTime(2026, 11, 16, 12)));
      expect(find.text(_freshWeek), findsNothing);
      expect(find.text(_allDone), findsOneWidget);
    });

    testWidgets('mood bugün loglanmadı + 11:00 sonrası → mood kartı', (
      tester,
    ) async {
      await _show(
        tester,
        _app(now: DateTime(2026, 11, 17, 12), moodLogged: false),
      );
      expect(find.text(_moodTitle), findsOneWidget);
    });

    testWidgets('mood loglanmadı ama 11:00 öncesi → mood kartı yok', (
      tester,
    ) async {
      await _show(
        tester,
        _app(now: DateTime(2026, 11, 17, 10), moodLogged: false),
      );
      expect(find.text(_moodTitle), findsNothing);
      expect(find.text(_allDone), findsOneWidget);
    });

    testWidgets('2 sa içindeki hatırlatmalı rutin akşamdan önce gelir', (
      tester,
    ) async {
      await _show(
        tester,
        _app(
          now: DateTime(2026, 11, 17, 21, 30),
          routines: [_routine('r1', 'Magnezyum', reminder: '22:00')],
        ),
      );
      expect(find.text('Magnezyum'), findsOneWidget);
      expect(find.text(_evening), findsNothing);
    });
  });

  group('kenar durumlar', () {
    testWidgets('hatırlatma penceresi: 30 dk geçmiş içeride, 31 dk dışarıda', (
      tester,
    ) async {
      final r = _routine('r1', 'Su içmek', reminder: '10:00');
      await _show(
        tester,
        _app(now: DateTime(2026, 11, 17, 10, 30), routines: [r]),
      );
      expect(find.text('10:00'), findsOneWidget); // zaman etiketi

      await _show(
        tester,
        _app(
          now: DateTime(2026, 11, 17, 10, 31),
          routines: [r],
          cardKey: UniqueKey(),
        ),
      );
      expect(find.text('10:00'), findsNothing);
      expect(find.text('bugün'), findsOneWidget); // bekleyen rutin, zamansız
    });

    testWidgets('hatırlatma penceresi: 120 dk içeride, 121 dk dışarıda', (
      tester,
    ) async {
      final r = _routine('r1', 'Su içmek', reminder: '12:00');
      await _show(tester, _app(now: DateTime(2026, 11, 17, 10), routines: [r]));
      expect(find.text('12:00'), findsOneWidget);

      await _show(
        tester,
        _app(
          now: DateTime(2026, 11, 17, 9, 59),
          routines: [r],
          cardKey: UniqueKey(),
        ),
      );
      expect(find.text('12:00'), findsNothing);
    });

    testWidgets('akşam + Pazartesi 21:30 → akşam kartı fresh-start\'ı yener', (
      tester,
    ) async {
      await _show(tester, _app(now: DateTime(2026, 11, 16, 21, 30)));
      expect(find.text(_evening), findsOneWidget);
      expect(find.text(_freshWeek), findsNothing);
    });
  });

  group('oturum içi erteleme (kalıcılık yok)', () {
    testWidgets(
      'Ertele: kart kalkar, aynı oturumda dönmez, yeniden kurulunca döner',
      (tester) async {
        final now = DateTime(2026, 11, 17, 9);
        final routines = [_routine('r1', 'Magnezyum', reminder: '09:30')];
        final key = GlobalKey();
        await _show(tester, _app(now: now, routines: routines, cardKey: key));
        expect(find.text('Magnezyum'), findsOneWidget);

        await tester.tap(find.text('Ertele'));
        await tester.pump();
        expect(find.text('Magnezyum'), findsNothing);
        expect(find.text(_allDone), findsOneWidget);

        // Aynı oturum: aynı State, yeniden pump → geri gelmez.
        await _show(tester, _app(now: now, routines: routines, cardKey: key));
        expect(find.text('Magnezyum'), findsNothing);
        await tester.pump(const Duration(minutes: 5));
        expect(find.text('Magnezyum'), findsNothing);

        // Yeniden kurulum (yeni key → yeni State): kart geri gelir.
        await _show(
          tester,
          _app(now: now, routines: routines, cardKey: UniqueKey()),
        );
        expect(find.text('Magnezyum'), findsOneWidget);
      },
    );

    testWidgets('Ertele yalnız o rutini gizler, diğeri sıradaki olur', (
      tester,
    ) async {
      final routines = [
        _routine('r1', 'Magnezyum', reminder: '09:30'),
        _routine('r2', 'Yürüyüş'),
      ];
      await _show(
        tester,
        _app(now: DateTime(2026, 11, 17, 9), routines: routines),
      );
      expect(find.text('Magnezyum'), findsOneWidget);
      await tester.tap(find.text('Ertele'));
      await tester.pump();
      expect(find.text('Magnezyum'), findsNothing);
      expect(find.text('Yürüyüş'), findsOneWidget);
    });

    testWidgets('Yarın (akşam): kalkar, dönmez, yeniden kurulunca döner', (
      tester,
    ) async {
      final now = DateTime(2026, 11, 17, 22);
      final key = GlobalKey();
      await _show(tester, _app(now: now, cardKey: key));
      expect(find.text(_evening), findsOneWidget);

      await tester.tap(find.text('Yarın'));
      await tester.pump();
      expect(find.text(_evening), findsNothing);
      expect(find.text(_allDone), findsOneWidget);

      await _show(tester, _app(now: now, cardKey: key));
      expect(find.text(_evening), findsNothing);

      await _show(tester, _app(now: now, cardKey: UniqueKey()));
      expect(find.text(_evening), findsOneWidget);
    });

    testWidgets(
      '"Bugün değil" (fresh-start): kalkar, dönmez, yeniden kurulunca döner',
      (tester) async {
        final now = DateTime(2026, 11, 16, 9);
        final key = GlobalKey();
        await _show(tester, _app(now: now, cardKey: key));
        expect(find.text(_freshWeek), findsOneWidget);

        await tester.tap(find.text('Bugün değil'));
        await tester.pump();
        expect(find.text(_freshWeek), findsNothing);
        expect(find.text(_allDone), findsOneWidget);

        await _show(tester, _app(now: now, cardKey: key));
        expect(find.text(_freshWeek), findsNothing);

        await _show(tester, _app(now: now, cardKey: UniqueKey()));
        expect(find.text(_freshWeek), findsOneWidget);
      },
    );
  });
}
