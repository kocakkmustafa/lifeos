import 'dart:async';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_review_batch.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';
import 'package:lifeos/features/brain/presentation/z_report_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

import '../../helpers/health_value_gate_fake.dart';
import '../../../integration_test/helpers/enter_text_with_focus.dart';
import '../../helpers/synthetic_ai_gateway.dart';

/// The synthetic transcript: it holds the numbers of [_metrics], so they are
/// preselected (a value with no source in it needs a tick, L2-061).
const _day = 'SYNTHETIC DAY. 2 litre su içtim, 8000 adım attım';
const _edited = 'EDITED SYNTHETIC DAY. 2 litre su içtim, 8000 adım attım';

/// Server-side metrics extraction result for the synthetic transcript.
const _metrics = {
  'metrics': [
    {
      'metricKind': 'water',
      'domain': 'health',
      'value': 2,
      'kind': 'total',
      'unit': 'L',
    },
    {
      'metricKind': 'steps',
      'domain': 'health',
      'value': 8000,
      'kind': 'total',
      'unit': 'steps',
    },
  ],
};

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

/// Embedding seam (LIFE-093: no on-device model). Returns a fixed vector so the
/// review save indexes cells; `embedGate` holds the reply to test late output.
class _Embedder implements BrainEmbedder {
  _Embedder({this.embedGate});
  final Completer<List<double>>? embedGate;
  final started = Completer<void>();
  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) {
    if (!started.isCompleted) started.complete();
    return embedGate?.future ?? Future.value([1, 0]);
  }
}

class _Fixture {
  _Fixture(this.embedder) {
    repo = DriftBrainRepository(db);
    index = DriftSemanticIndex(db);
    // Cells are seeded raw (unstamped): a single-account device after upgrade.
    store = BrainStore(
      repository: repo,
      index: index,
      erase: db.eraseAll,
      legacyClaimant: (owner) => owner,
    );
    container = ProviderContainer(
      overrides: [
        brainStoreProvider.overrideWithValue(store),
        brainEmbedderProvider.overrideWithValue(embedder),
        premiumServiceProvider.overrideWithValue(const _Premium()),
        // Since ae69541d extraction runs only through the AI gateway after
        // an exact-text consent; the transcript is the only text sent.
        aiGatewayClientProvider.overrideWithValue(
          syntheticAiGateway(result: (_) => _metrics, posts: posts),
        ),
      ],
    );
  }
  final posts = <Map<String, dynamic>>[];
  final _Embedder embedder;
  final db = BrainDatabase(NativeDatabase.memory());
  late final DriftBrainRepository repo;
  late final DriftSemanticIndex index;
  late final BrainStore store;
  late final ProviderContainer container;
  Widget app(String locale) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ZReportScreen(),
    ),
  );
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await store.close();
    await db.close();
  }

  Cell existing(String kind) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return Cell(
      id: 'SYNTHETIC_EXISTING_$kind',
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: kind,
      label: 'SYNTHETIC EXISTING',
      occurredAt: day,
      recordedAt: day,
      provenance: Provenance.userStated,
      data: {'value': 777.0, 'unit': 'ml'},
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<void> tap(WidgetTester tester, String label) async {
    final button = find.widgetWithText(LifeButton, label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> waitFor(
    WidgetTester tester,
    Future<bool> Function() ready,
  ) async {
    for (var i = 0; i < 80; i++) {
      if (await ready()) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    fail('Synthetic UI operation did not reach expected state');
  }

  for (final language in ['en', 'tr']) {
    Future<_Fixture> setup(WidgetTester tester, {_Embedder? embedder}) async {
      tester.view.physicalSize = const Size(1000, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = _Fixture(embedder ?? _Embedder());
      addTearDown(() => fixture.close(tester));
      return fixture;
    }

    Future<void> preview(WidgetTester tester, AppLocalizations l10n) async {
      await enterTextWithFocus(tester, find.byType(TextField), _day);
      // No pumpAndSettle while the gateway request is pending: the progress
      // animation would advance fake time past the client's timeout. The
      // synthetic transport completes on real event-loop turns (waitFor).
      final process = find.widgetWithText(LifeButton, l10n.brainZReportTitle);
      await tester.ensureVisible(process);
      await tester.tap(process);
      await waitFor(
        tester,
        () async => find.text(l10n.aiShareSend).evaluate().isNotEmpty,
      );
      await tester.tap(find.text(l10n.aiShareSend));
      await tester.pump();
      await waitFor(
        tester,
        () async =>
            find.text(l10n.brainZReportPreviewTitle).evaluate().isNotEmpty,
      );
    }

    testWidgets(
      '$language preview edit discard confirm and undo preserves unrelated records',
      (tester) async {
        final f = await setup(tester);
        final l10n = await AppLocalizations.delegate.load(Locale(language));
        final existing = f.existing('unrelated');
        await f.repo.upsertCell(existing);
        await f.index.put(existing.id, [1, 0]);
        final snapshot = reviewCellSnapshot(existing);
        await tester.pumpWidget(f.app(language));
        await tester.pumpAndSettle();
        await preview(tester, l10n);
        // Only the reviewed transcript left the device; nothing was saved.
        expect(f.posts.single['text'], _day);
        // L2-177: what the online AI made is marked as such, on each value.
        expect(
          find.byKey(const ValueKey('ai-made-tag')),
          findsNWidgets(find.byType(CheckboxListTile).evaluate().length),
        );
        expect(await f.repo.cellCount(), 1);
        expect(await f.index.size(), 1);
        expect(find.text('2000 ml'), findsOneWidget);
        await enterTextWithFocus(tester, find.byType(TextField), _edited);
        await tester.pump();
        expect(find.text(l10n.brainZReportConfirmSelected), findsNothing);
        expect(await f.repo.cellCount(), 1);
        await preview(tester, l10n);
        await tap(tester, l10n.brainZReportDiscardPreview);
        expect(find.text(l10n.brainZReportPreviewTitle), findsNothing);
        expect(await f.repo.cellCount(), 1);
        await preview(tester, l10n);
        await tap(tester, l10n.brainZReportConfirmSelected);
        await waitFor(
          tester,
          () async =>
              await f.repo.cellCount() == 3 &&
              find.text(l10n.brainZReportUndoSaved).evaluate().isNotEmpty,
        );
        expect(await f.index.size(), 3);
        expect(find.text(l10n.brainZReportResultProcessed(2)), findsOneWidget);
        await tap(tester, l10n.brainZReportUndoSaved);
        await waitFor(tester, () async => await f.repo.cellCount() == 1);
        expect(await f.index.size(), 1);
        expect(await f.db.select(f.db.edges).get(), isEmpty);
        expect(
          reviewCellSnapshot((await f.repo.cellById(existing.id))!),
          snapshot,
        );
        expect(find.text(l10n.brainZReportSaveUndone), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      '$language existing daily measurement is disabled and never duplicated',
      (tester) async {
        final f = await setup(tester);
        final l10n = await AppLocalizations.delegate.load(Locale(language));
        final existing = f.existing('water');
        await f.repo.upsertCell(existing);
        final snapshot = reviewCellSnapshot(existing);
        await tester.pumpWidget(f.app(language));
        await tester.pumpAndSettle();
        await preview(tester, l10n);
        final tile = tester
            .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
            .singleWhere((t) => (t.title as Text).data == 'water');
        expect(tile.value, isFalse);
        expect(tile.onChanged, isNull);
        expect(find.text(l10n.brainZReportAlreadyRecorded), findsOneWidget);
        // L2-177: the AI mark sits on each value the AI made (two cells),
        // and the value already saved is listed below its cell, not under a
        // mark of its own.
        final tags = find.byKey(const ValueKey('ai-made-tag'));
        expect(tags, findsNWidgets(2));
        final saved = tester.getTopLeft(find.text('SYNTHETIC EXISTING')).dy;
        final waterTitle = tester.getTopLeft(find.text('water')).dy;
        final tagYs = [
          for (final e in tags.evaluate())
            tester.getTopLeft(find.byWidget(e.widget)).dy,
        ];
        expect(
          tagYs.where((y) => y < waterTitle && y > waterTitle - 60),
          hasLength(1),
        );
        expect(tagYs.where((y) => y > waterTitle && y < saved), isEmpty);
        await tap(tester, l10n.brainZReportConfirmSelected);
        await waitFor(
          tester,
          () async =>
              find.text(l10n.brainZReportUndoSaved).evaluate().isNotEmpty,
        );
        expect(await f.repo.cellCount(), 2);
        expect(
          reviewCellSnapshot((await f.repo.cellById(existing.id))!),
          snapshot,
        );
        await tap(tester, l10n.brainZReportUndoSaved);
        await waitFor(tester, () async => await f.repo.cellCount() == 1);
        expect(
          reviewCellSnapshot((await f.repo.cellById(existing.id))!),
          snapshot,
        );
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      '$language failed save preserves draft then retry succeeds; changed undo is refused',
      (tester) async {
        final f = await setup(tester);
        final l10n = await AppLocalizations.delegate.load(Locale(language));
        await f.db.customStatement(
          "CREATE TRIGGER fail_steps BEFORE INSERT ON cells WHEN NEW.kind='steps' BEGIN SELECT RAISE(ABORT,'synthetic'); END",
        );
        await tester.pumpWidget(f.app(language));
        await tester.pumpAndSettle();
        await preview(tester, l10n);
        await tap(tester, l10n.brainZReportConfirmSelected);
        await waitFor(
          tester,
          () async =>
              find.text(l10n.brainZReportReviewFailed).evaluate().isNotEmpty,
        );
        expect(await f.repo.cellCount(), 0);
        expect(await f.index.size(), 0);
        expect(
          (tester.widget<TextField>(find.byType(TextField))).controller!.text,
          _day,
        );
        await f.db.customStatement('DROP TRIGGER fail_steps');
        await tap(tester, l10n.brainZReportConfirmSelected);
        await waitFor(
          tester,
          () async =>
              find.text(l10n.brainZReportUndoSaved).evaluate().isNotEmpty,
        );
        final cell = (await f.repo.queryCells()).first;
        await f.repo.upsertCell(
          cell.copyWith(data: {...cell.data, 'value': 888.0}),
        );
        await tap(tester, l10n.brainZReportUndoSaved);
        await waitFor(
          tester,
          () async =>
              find.text(l10n.brainZReportReviewFailed).evaluate().isNotEmpty,
        );
        expect(await f.repo.cellCount(), 2);
        expect(await f.index.size(), 2);
        expect((await f.repo.cellById(cell.id))!.data['value'], 888);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      '$language a save the person did not agree to is no failure; the review '
      'stays',
      (tester) async {
        final gate = bindFakeHealthGate();
        final f = await setup(tester);
        final l10n = await AppLocalizations.delegate.load(Locale(language));
        await tester.pumpWidget(f.app(language));
        await tester.pumpAndSettle();
        await preview(tester, l10n);
        await tap(tester, l10n.brainZReportConfirmSelected);
        await waitFor(tester, () async => gate.asked.isNotEmpty);
        await tester.pumpAndSettle();
        expect(await f.repo.cellCount(), 0);
        expect(find.text(l10n.brainZReportReviewFailed), findsNothing);
        expect(find.text(l10n.brainZReportConfirmSelected), findsOneWidget);
      },
    );
    testWidgets(
      '$language reset during confirmation cannot publish or save late embedding output',
      (tester) async {
        final gate = Completer<List<double>>();
        final embedder = _Embedder(embedGate: gate);
        final f = await setup(tester, embedder: embedder);
        final l10n = await AppLocalizations.delegate.load(Locale(language));
        await tester.pumpWidget(f.app(language));
        await tester.pumpAndSettle();
        await preview(tester, l10n);
        final button = find.widgetWithText(
          LifeButton,
          l10n.brainZReportConfirmSelected,
        );
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();
        await embedder.started.future;
        await f.container.read(brainSessionProvider.notifier).erase();
        gate.complete([1, 0]);
        await tester.pumpAndSettle();
        expect(await f.repo.cellCount(), 0);
        expect(await f.index.size(), 0);
        expect(find.text(l10n.brainZReportResultProcessed(2)), findsNothing);
        expect(find.text(_day), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
