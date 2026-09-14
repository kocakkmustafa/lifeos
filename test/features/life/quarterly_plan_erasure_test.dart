import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/features/life/data/repositories/quarterly_plan_repository.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/life/presentation/screens/quarterly_plan_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// Faults only gate reads/deletion; successful operations use the real repository.
class ControlledPlanRepository extends QuarterlyPlanRepository {
  bool failDelete = false;
  bool failReadsAfterDelete = false;
  bool _failReads = false;
  Completer<void>? holdNextAll;
  Completer<void>? capturedAll;
  Completer<void>? deleteDone;
  Completer<void>? resumeDelete;
  Completer<void>? enteredDelete;
  bool failHeldAll = false;
  int deleteCalls = 0;

  @override
  Future<QuarterlyPlan?> getActivePlan() {
    if (_failReads) throw StateError('fixture read failed');
    return super.getActivePlan();
  }

  @override
  Future<List<QuarterlyPlan>> getAllPlans() async {
    final gate = holdNextAll;
    holdNextAll = null;
    final snapshot = await super.getAllPlans();
    if (gate != null) {
      capturedAll!.complete();
      await gate.future;
      if (failHeldAll) throw StateError('fixture stale read failed');
    }
    return snapshot;
  }

  @override
  Future<void> deletePlan(String id) async {
    deleteCalls++;
    try {
      enteredDelete?.complete();
      if (resumeDelete != null) await resumeDelete!.future;
      if (failDelete) throw StateError('fixture delete failed');
      await super.deletePlan(id);
      _failReads = failReadsAfterDelete;
    } finally {
      deleteDone?.complete();
    }
  }
}

QuarterlyPlan fixturePlan(String id, {bool past = false}) {
  final now = DateTime.now();
  return QuarterlyPlan(
    id: id,
    title: 'Private $id title',
    vision: 'Private $id vision',
    startDate: now.subtract(Duration(days: past ? 100 : 2)),
    endDate: now.add(Duration(days: past ? -10 : 80)),
    goals: [
      QuarterlyGoal(
        id: 'goal-$id',
        title: 'Private $id goal',
        module: 'health',
        targetValue: 20,
      ),
    ],
  );
}

void main() {
  late Directory temp;
  late ControlledPlanRepository repo;
  late ProviderContainer container;
  late QuarterlyPlanNotifier notifier;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('lifeos_quarterly_erasure_');
    Hive.init(temp.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List<int>.generate(32, (i) => i));
    repo = ControlledPlanRepository();
    await repo.savePlan(fixturePlan('active'));
    await repo.savePlan(fixturePlan('past', past: true));
    container = ProviderContainer(
      overrides: [quarterlyPlanRepositoryProvider.overrideWithValue(repo)],
    );
    notifier = container.read(quarterlyPlanProvider.notifier);
    await notifier.refresh();
  });

  tearDown(() async {
    container.dispose();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await temp.delete(recursive: true);
  });

  Future<void> showPlan(WidgetTester tester, String locale) async {
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const QuarterlyPlanScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );
    expect(find.text('Private active title'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );
  }

  for (final locale in ['en', 'tr']) {
    testWidgets(
      '$locale confirmed deletion removes private text from mounted UI',
      (tester) async {
        await showPlan(tester, locale);
        await tester.runAsync(() async {
          repo.deleteDone = Completer<void>();
          await tester.tap(
            find.widgetWithText(TextButton, locale == 'en' ? 'Delete' : 'Sil'),
          );
          await repo.deleteDone!.future.timeout(const Duration(seconds: 5));
        });
        await tester.pumpAndSettle();
        expect(find.text('Private active title'), findsNothing);
        expect(find.text('Private active vision'), findsNothing);
        expect(find.text('Private active goal'), findsNothing);
        expect(repo.deleteCalls, 1);
        expect(await tester.runAsync(() => repo.getPlanById('active')), isNull);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$locale failed deletion stays visible and reports a localized error',
      (tester) async {
        await showPlan(tester, locale);
        repo.failDelete = true;
        await tester.runAsync(() async {
          repo.deleteDone = Completer<void>();
          await tester.tap(
            find.widgetWithText(TextButton, locale == 'en' ? 'Delete' : 'Sil'),
          );
          await repo.deleteDone!.future.timeout(const Duration(seconds: 5));
        });
        await tester.pumpAndSettle();
        expect(find.text('Private active title'), findsOneWidget);
        expect(
          find.text(
            locale == 'en'
                ? 'Something went wrong. Please try again.'
                : 'Bir hata oluştu. Lütfen tekrar deneyin.',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('$locale cancel never calls deletion or hides the plan', (
      tester,
    ) async {
      await showPlan(tester, locale);
      await tester.tap(
        find.widgetWithText(TextButton, locale == 'en' ? 'Cancel' : 'İptal'),
      );
      await tester.pumpAndSettle();
      expect(repo.deleteCalls, 0);
      expect(find.text('Private active title'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test(
    'copyWith distinguishes explicitly clearing a plan from omitting it',
    () {
      final before = container.read(quarterlyPlanProvider);
      expect(
        before.copyWith(isLoading: true).activePlan,
        same(before.activePlan),
      );
      expect(before.copyWith(activePlan: null).activePlan, isNull);
      expect(before.copyWith(activePlan: null).allPlans, same(before.allPlans));
    },
  );

  test(
    'real delete removes retained title, vision and goals before returning',
    () async {
      await notifier.deletePlan('active');
      expect(await repo.getPlanById('active'), isNull);
      expect(container.read(quarterlyPlanProvider).activePlan, isNull);
      expect(container.read(quarterlyPlanProvider).allPlans.map((p) => p.id), [
        'past',
      ]);
      await notifier.refresh();
      expect(container.read(quarterlyPlanProvider).activePlan, isNull);
    },
  );

  test(
    'refresh clears a plan removed through another repository instance',
    () async {
      await QuarterlyPlanRepository().deletePlan('active');
      await notifier.refresh();
      expect(container.read(quarterlyPlanProvider).activePlan, isNull);
    },
  );

  test(
    'deleting a past plan retains the unrelated active plan and contents',
    () async {
      await notifier.deletePlan('past');
      final state = container.read(quarterlyPlanProvider);
      expect(state.activePlan!.id, 'active');
      expect(state.activePlan!.vision, 'Private active vision');
      expect(state.activePlan!.goals.single.title, 'Private active goal');
      expect(state.allPlans.map((p) => p.id), ['active']);
    },
  );

  test(
    'failed disk deletion propagates and never pretends to clear the plan',
    () async {
      repo.failDelete = true;
      await expectLater(notifier.deletePlan('active'), throwsStateError);
      expect(await repo.getPlanById('active'), isNotNull);
      expect(container.read(quarterlyPlanProvider).activePlan!.id, 'active');
    },
  );

  test(
    'a post-delete read failure cannot keep the deleted plan visible',
    () async {
      repo.failReadsAfterDelete = true;
      await notifier.deletePlan('active');
      expect(await repo.getPlanById('active'), isNull);
      final state = container.read(quarterlyPlanProvider);
      expect(state.error, contains('fixture read failed'));
      expect(state.activePlan, isNull);
      expect(state.allPlans.map((p) => p.id), ['past']);
    },
  );

  test('a pre-delete delayed read cannot republish the erased plan', () async {
    final release = Completer<void>();
    repo.holdNextAll = release;
    repo.capturedAll = Completer<void>();
    final oldRefresh = notifier.refresh();
    await repo.capturedAll!.future;
    await notifier.deletePlan('active');
    release.complete();
    await oldRefresh;
    expect(await repo.getPlanById('active'), isNull);
    final state = container.read(quarterlyPlanProvider);
    expect(state.activePlan, isNull);
    expect(state.allPlans.map((p) => p.id), ['past']);
  });

  test(
    'a superseded read failure cannot overwrite the deletion result',
    () async {
      final release = Completer<void>();
      repo.holdNextAll = release;
      repo.capturedAll = Completer<void>();
      repo.failHeldAll = true;
      final oldRefresh = notifier.refresh();
      await repo.capturedAll!.future;
      await notifier.deletePlan('active');
      release.complete();
      await oldRefresh;
      final state = container.read(quarterlyPlanProvider);
      expect(state.activePlan, isNull);
      expect(state.error, isNull);
      expect(state.isLoading, isFalse);
    },
  );

  test(
    'deleted plan remains absent after encrypted box close and reopen',
    () async {
      await notifier.deletePlan('active');
      await Hive.box<Map>(QuarterlyPlanRepository.boxName).close();
      final reopened = QuarterlyPlanRepository();
      expect(await reopened.getPlanById('active'), isNull);
      expect(await reopened.getActivePlan(), isNull);
      expect((await reopened.getAllPlans()).single.id, 'past');
    },
  );

  test(
    'pending read can finish after its provider container is disposed',
    () async {
      final other = ProviderContainer(
        overrides: [quarterlyPlanRepositoryProvider.overrideWithValue(repo)],
      );
      final reader = other.read(quarterlyPlanProvider.notifier);
      await reader.refresh();
      final release = Completer<void>();
      repo.holdNextAll = release;
      repo.capturedAll = Completer<void>();
      final pending = reader.refresh();
      await repo.capturedAll!.future;
      other.dispose();
      release.complete();
      await expectLater(pending, completes);
    },
  );

  test(
    'pending deletion finishes without writing into a disposed provider',
    () async {
      final other = ProviderContainer(
        overrides: [quarterlyPlanRepositoryProvider.overrideWithValue(repo)],
      );
      final writer = other.read(quarterlyPlanProvider.notifier);
      await writer.refresh();
      repo.resumeDelete = Completer<void>();
      repo.enteredDelete = Completer<void>();
      final pending = writer.deletePlan('active');
      await repo.enteredDelete!.future;
      other.dispose();
      repo.resumeDelete!.complete();
      await expectLater(pending, completes);
      expect(await repo.getPlanById('active'), isNull);
    },
  );

  test(
    'normal create and update still select and refresh the new active plan',
    () async {
      await notifier.deletePlan('active');
      final now = DateTime.now();
      await notifier.createPlan(
        title: 'New plan',
        startDate: now.subtract(const Duration(days: 1)),
        endDate: now.add(const Duration(days: 83)),
      );
      final created = container.read(quarterlyPlanProvider).activePlan!;
      expect(created.title, 'New plan');
      await notifier.updateVision(created.id, 'New vision');
      expect(
        container.read(quarterlyPlanProvider).activePlan!.vision,
        'New vision',
      );
      expect((await repo.getPlanById(created.id))!.vision, 'New vision');
    },
  );
}
