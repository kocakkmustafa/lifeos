import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/health_write_repository_impl.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_entry_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/marker_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _GatedBloodworkRepository extends HealthWriteRepositoryImpl {
  _GatedBloodworkRepository(super.db);

  Future<void> Function()? beforeRead;
  Future<void> Function()? beforeSave;
  Future<void>? pendingSave;

  @override
  Future<void> saveBloodworkEntry(Map<String, dynamic> entry) {
    final work = () async {
      await beforeSave?.call();
      await super.saveBloodworkEntry(entry);
    }();
    pendingSave = work;
    return work;
  }

  @override
  Future<List<Map<String, dynamic>>> getBloodworkEntries() async {
    await beforeRead?.call();
    return super.getBloodworkEntries();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late _GatedBloodworkRepository repo;
  late ProviderContainer container;
  late GoRouter router;
  late ValueNotifier<Locale> locale;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_bloodwork_locale_');
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List.generate(32, (i) => (i * 7 + 3) % 256));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = _GatedBloodworkRepository(db);
    container = ProviderContainer(
      overrides: [healthWriteRepositoryProvider.overrideWithValue(repo)],
    );
    locale = ValueNotifier(const Locale('en'));
    router = GoRouter(
      initialLocation: '/health/bloodwork',
      routes: [
        GoRoute(
          path: '/health/bloodwork',
          builder: (_, _) => const BloodworkScreen(),
        ),
        GoRoute(
          path: '/health/bloodwork/entry',
          builder: (_, _) => const BloodworkEntryScreen(),
        ),
        GoRoute(
          path: '/health/bloodwork/marker/:id',
          builder: (_, state) =>
              MarkerDetailScreen(markerId: state.pathParameters['id']!),
        ),
      ],
    );
  });

  tearDown(() async {
    router.dispose();
    locale.dispose();
    container.dispose();
    await db.close();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await fixture.delete(recursive: true);
  });

  Future<void> settleIO(
    WidgetTester tester, {
    Duration timeout = const Duration(seconds: 10),
    int? savedEntryCount,
  }) async {
    final elapsed = Stopwatch()..start();
    while (true) {
      // Real Hive IO needs its event loop; fake-time pumps alone cannot finish
      // it while an indeterminate progress indicator keeps scheduling frames.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      final entries = container.read(bloodworkEntriesProvider);
      final hasSpinner = find
          .byType(CircularProgressIndicator)
          .evaluate()
          .isNotEmpty;
      // The entry form has no spinner: its cached list may be ready while
      // the new write is still pending. Require the returned route and data.
      final savedRouteReady =
          savedEntryCount == null ||
          (find.byType(BloodworkScreen).evaluate().isNotEmpty &&
              find.byType(BloodworkEntryScreen).evaluate().isEmpty &&
              entries.asData?.value.length == savedEntryCount);
      if (!entries.isLoading && !hasSpinner && savedRouteReady) {
        expect(entries.hasError, isFalse);
        break;
      }
      if (elapsed.elapsed >= timeout) {
        throw TestFailure(
          'Timed out waiting for bloodwork IO and loading UI '
          '(savedEntryCount=$savedEntryCount, savedRouteReady=$savedRouteReady)',
        );
      }
    }
    await tester.pumpAndSettle();
  }

  Widget app() => UncontrolledProviderScope(
    container: container,
    child: ValueListenableBuilder<Locale>(
      valueListenable: locale,
      builder: (_, active, _) => MaterialApp.router(
        locale: active,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(),
        routerConfig: router,
      ),
    ),
  );

  testWidgets('settles a delayed real encrypted Hive read', (tester) async {
    final gate = Completer<void>();
    repo.beforeRead = () => gate.future;
    Timer? release;
    await tester.runAsync(() => tester.pumpWidget(app()));
    await tester.pump();
    expect(container.read(bloodworkEntriesProvider).isLoading, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.runAsync(() async {
      release = Timer(const Duration(milliseconds: 350), gate.complete);
    });
    try {
      await settleIO(tester);
      expect(gate.isCompleted, isTrue);
      expect(container.read(bloodworkEntriesProvider).requireValue, isEmpty);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      release?.cancel();
      if (!gate.isCompleted) gate.complete();
      await tester.runAsync(
        () => container.read(bloodworkEntriesProvider.future),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('pending bloodwork read fails with a bounded diagnostic', (
    tester,
  ) async {
    final gate = Completer<void>();
    repo.beforeRead = () => gate.future;
    await tester.runAsync(() => tester.pumpWidget(app()));
    await tester.pump();
    try {
      await expectLater(
        settleIO(tester, timeout: const Duration(milliseconds: 50)),
        throwsA(
          isA<TestFailure>().having(
            (e) => e.message,
            'diagnostic',
            contains('Timed out waiting for bloodwork IO'),
          ),
        ),
      );
      expect(gate.isCompleted, isFalse);
      expect(container.read(bloodworkEntriesProvider).isLoading, isTrue);
    } finally {
      gate.complete();
      await tester.runAsync(
        () => container.read(bloodworkEntriesProvider.future),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('settles a delayed real encrypted Hive write and route return', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final gate = Completer<void>();
    repo.beforeSave = () => gate.future;
    Timer? release;
    await tester.runAsync(() => tester.pumpWidget(app()));
    await settleIO(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await settleIO(tester);
    await tester.enterText(find.byType(TextField).first, '7,25');
    await tester.pumpAndSettle();
    final l10n = lookupAppLocalizations(const Locale('en'));
    await tester.runAsync(
      () => tester.tap(find.text(l10n.healthBloodworkSaveButton)),
    );
    expect(repo.pendingSave, isNotNull);
    expect(find.byType(BloodworkEntryScreen), findsOneWidget);
    expect(container.read(bloodworkEntriesProvider).requireValue, isEmpty);
    await tester.runAsync(() async {
      release = Timer(const Duration(milliseconds: 350), gate.complete);
    });
    try {
      await settleIO(tester, savedEntryCount: 1);
      expect(gate.isCompleted, isTrue, reason: 'Must not accept the old list');
      expect(find.byType(BloodworkScreen), findsOneWidget);
      expect(find.byType(BloodworkEntryScreen), findsNothing);
      final saved = await tester.runAsync(repo.getBloodworkEntries);
      expect(saved, hasLength(1));
      expect(saved!.single['value'], 7.25);
      expect(container.read(bloodworkEntriesProvider).requireValue, saved);
      expect(tester.takeException(), isNull);
    } finally {
      release?.cancel();
      if (!gate.isCompleted) gate.complete();
      await tester.runAsync(() => repo.pendingSave!);
      await tester.pump();
      await settleIO(tester, savedEntryCount: 1);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('pending bloodwork write fails with a bounded diagnostic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final gate = Completer<void>();
    repo.beforeSave = () => gate.future;
    await tester.runAsync(() => tester.pumpWidget(app()));
    await settleIO(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await settleIO(tester);
    await tester.enterText(find.byType(TextField).first, '7,25');
    await tester.pumpAndSettle();
    final l10n = lookupAppLocalizations(const Locale('en'));
    await tester.runAsync(
      () => tester.tap(find.text(l10n.healthBloodworkSaveButton)),
    );
    expect(repo.pendingSave, isNotNull);
    try {
      await expectLater(
        settleIO(
          tester,
          savedEntryCount: 1,
          timeout: const Duration(milliseconds: 50),
        ),
        throwsA(
          isA<TestFailure>().having(
            (e) => e.message,
            'diagnostic',
            contains('savedEntryCount=1, savedRouteReady=false'),
          ),
        ),
      );
      expect(gate.isCompleted, isFalse);
      expect(find.byType(BloodworkEntryScreen), findsOneWidget);
      expect(container.read(bloodworkEntriesProvider).requireValue, isEmpty);
    } finally {
      gate.complete();
      await tester.runAsync(() => repo.pendingSave!);
      await tester.pump();
      await settleIO(tester, savedEntryCount: 1);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  for (final first in ['en', 'tr']) {
    testWidgets(
      '$first form language switch preserves selected ID, decimal and raw note through disk reopen',
      (tester) async {
        tester.view.physicalSize = const Size(900, 1900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        locale.value = Locale(first);
        await tester.runAsync(() => tester.pumpWidget(app()));
        await settleIO(tester);
        await tester.tap(find.byType(FloatingActionButton));
        await settleIO(tester);
        await tester.tap(find.text('Hemoglobin'));
        await tester.pumpAndSettle();
        final search = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.prefixIcon is Icon,
        );
        await tester.enterText(
          search,
          first == 'en' ? 'white blood' : 'lökosit',
        );
        await tester.pump();
        await tester.tap(
          find.text(first == 'en' ? 'White blood cells' : 'Lökosit'),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, '7,25');
        const note = 'My own lab note — Türkçe stays unchanged';
        await tester.enterText(find.byType(TextField).last, note);
        final second = first == 'en' ? 'tr' : 'en';
        locale.value = Locale(second);
        await tester.pumpAndSettle();
        expect(
          find.text(second == 'en' ? 'White blood cells' : 'Lökosit'),
          findsOneWidget,
        );
        expect(find.text('7,25'), findsOneWidget);
        expect(find.text(note), findsOneWidget);
        final l10n = lookupAppLocalizations(Locale(second));
        await tester.runAsync(
          () => tester.tap(find.text(l10n.healthBloodworkSaveButton)),
        );
        await settleIO(tester, savedEntryCount: 1);
        expect(find.byType(BloodworkScreen), findsOneWidget);
        expect(find.byType(BloodworkEntryScreen), findsNothing);
        expect(
          find.text(second == 'en' ? 'White blood cells' : 'Lökosit'),
          findsOneWidget,
        );
        final saved = await tester.runAsync(repo.getBloodworkEntries);
        expect(saved, hasLength(1));
        final row = saved!.single;
        expect(row['markerId'], 'wbc');
        expect(row['value'], 7.25);
        expect(row['note'], note);
        expect(DateTime.tryParse(row['date'] as String), isNotNull);
        expect(row.containsKey('name'), isFalse);
        await tester.tap(
          find.text(second == 'en' ? 'White blood cells' : 'Lökosit'),
        );
        await settleIO(tester);
        expect(
          GoRouterState.of(
            tester.element(find.byType(MarkerDetailScreen)),
          ).uri.path,
          '/health/bloodwork/marker/wbc',
        );
        expect(find.byType(MarkerDetailScreen), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() async {
          await Hive.close();
          final reread = await HealthWriteRepositoryImpl(
            db,
          ).getBloodworkEntries();
          expect(reread, [row]);
        });
        container.invalidate(bloodworkEntriesProvider);
        locale.value = Locale(first);
        router.go('/health/bloodwork');
        await tester.runAsync(() => tester.pumpWidget(app()));
        await settleIO(tester);
        expect(
          find.text(first == 'en' ? 'White blood cells' : 'Lökosit'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
