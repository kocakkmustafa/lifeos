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
      if (!entries.isLoading && !hasSpinner) {
        expect(entries.hasError, isFalse);
        break;
      }
      if (elapsed.elapsed >= timeout) {
        throw TestFailure('Timed out waiting for bloodwork IO and loading UI');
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
}
