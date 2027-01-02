// L2-175: what the real writers put in the records, through the app's own
// summary: only a value the person gave goes, and only in its own area.
// Invented values only.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Routine _routine(String id, String name, String module) => Routine(
  id: id,
  moduleType: module,
  name: name,
  frequency: 'daily',
  frequencyType: 'daily',
  specificDays: '[]',
  critical: false,
  streakType: 'flexible',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

final _all = {
  for (final r in [
    _routine('weight', 'Kilo tart', 'life'),
    _routine('read', 'Kitap', 'education'),
    _routine('pressure', 'Read blood pressure', 'education'),
    _routine('check', 'Cancer screening', 'life'),
  ])
    r.id: r,
};

class _Routines implements RoutineRepository {
  @override
  Future<Routine?> byId(String id) async => _all[id];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// The money store is not what is tested: it takes the rows and keeps none.
class _Money implements FinanceEntryService {
  @override
  dynamic noSuchMethod(Invocation i) => Future.value(<String>[]);
}

/// Gives [_gone] once, as a cell that is removed right after.
class _OnceRepo implements BrainRepository {
  var _asked = 0;
  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) async => _asked++ == 0
      ? [
          Cell(
            id: 'src:file:1',
            family: CellFamily.measurement,
            domain: LifeDomain.education,
            kind: 'reading',
            label: 'reading',
            occurredAt: DateTime.now(),
            recordedAt: DateTime.now(),
            provenance: Provenance.userStated,
            data: const {'value': 20},
          ),
        ]
      : const [];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProviderContainer c;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    c = ProviderContainer(
      overrides: [
        routineRepositoryProvider.overrideWithValue(_Routines()),
        financeEntryServiceProvider.overrideWithValue(_Money()),
        mcpLocalizationsProvider.overrideWithValue(
          lookupAppLocalizations(const Locale('en')),
        ),
      ],
    );
  });
  tearDown(() => c.dispose());

  Future<Map<String, Map<String, Object?>>> metrics() async {
    final p = await c.read(mcpPreviewProvider)(offeredMcpCategories(), 7);
    return (p.summary['metrics']! as Map).map(
      (k, v) => MapEntry(k as String, (v as Map).cast<String, Object?>()),
    );
  }

  Future<void> spend(double amount, String id) =>
      CaptureBrainBridge.fromService(
        c.read(brainServiceProvider),
      ).ingest(CaptureType.expense, amount, DateTime.now(), mutationId: id);

  Future<void> import(ImportRow row) async {
    final result = await c
        .read(importApplyServiceProvider)
        .apply(
          ImportPlan([
            ImportPlanItem(row: row, decision: ImportRowDecision.apply),
          ]),
        );
    expect(result.written, 1);
  }

  ImportRow expense(double amount) => ImportRow(
    kind: ImportRowKind.financeExpense,
    date: DateTime.now(),
    sourceLine: 1,
    amount: amount,
  );

  test('the spending the person entered goes; with a file on top it does '
      'not', () async {
    await spend(40, 'e1');
    await spend(2, 'e2');
    expect((await metrics())['spending']!['days'], hasLength(1));
    expect(((await metrics())['spending']!['days']! as Map).values.single, 42);
    expect(
      (await c.read(mcpPreviewProvider)({McpCategory.finance}, 7)).withheld,
      0,
    );
    await import(expense(4321));
    expect(await metrics(), isNot(contains('spending')));
    expect(
      (await c.read(mcpPreviewProvider)({McpCategory.finance}, 7)).withheld,
      1,
    );
    // Another entry of their own does not hide the file's amount.
    await spend(1, 'e3');
    expect(await metrics(), isNot(contains('spending')));
  });

  test('a file first, then an entry of the person: still not', () async {
    await import(expense(4321));
    expect(await metrics(), isEmpty);
    await spend(1, 'e1');
    expect(await metrics(), isEmpty);
  });

  for (final id in ['imp-b1-0', 'imr-b1-r1', 'file:imp-b1-0']) {
    test('an amount of a file that is named ($id): still not', () async {
      await spend(4321, id);
      expect(await metrics(), isNot(contains('spending')));
      await spend(1, 'e1');
      expect(await metrics(), isNot(contains('spending')));
      expect(
        (await c.read(mcpPreviewProvider)({McpCategory.finance}, 7)).withheld,
        1,
      );
    });
  }

  test('a mood from a file is marked as such', () async {
    await import(
      ImportRow(
        kind: ImportRowKind.mood,
        date: DateTime.now(),
        sourceLine: 1,
        mood: 4,
      ),
    );
    final cells = await c
        .read(brainRepositoryProvider)
        .queryCells(kind: 'mood');
    expect(cells.single.data[kCellHoldsImported], isTrue);
  });

  test('a kind guessed from the name of a routine does not go, and the '
      'screen is told so', () async {
    final sync = RoutineBrainSync(
      brain: c.read(brainServiceProvider),
      lookupRoutine: (id) async => _all[id],
    );
    for (final id in _all.keys) {
      expect(
        await sync.ingestCompletion(
          routineId: id,
          date: DateTime.now(),
          value: 81.5,
        ),
        isNotNull,
      );
    }
    final kinds = [
      for (final cell in await c.read(brainRepositoryProvider).queryCells())
        cell.kind,
    ];
    expect(kinds, containsAll(['weight', 'reading', 'screen_time']));
    final p = await c.read(mcpPreviewProvider)(offeredMcpCategories(), 7);
    expect(p.summary['metrics'], isEmpty);
    // Weight is of a closed area, which is not offered at all.
    expect(p.withheld, 2);
  });

  test('a value of a source removed while the summary is made keeps its kind '
      'out', () async {
    final day = DateTime.now().toIso8601String().substring(0, 10);
    final own = ProviderContainer(
      overrides: [
        brainRepositoryProvider.overrideWithValue(_OnceRepo()),
        routineRepositoryProvider.overrideWithValue(_Routines()),
        mcpLocalizationsProvider.overrideWithValue(
          lookupAppLocalizations(const Locale('en')),
        ),
        brainCrossMetricInsightsProvider.overrideWith(
          (ref) async => BrainInsightsView(
            insights: const [],
            labels: const {},
            domains: const {'reading': LifeDomain.education},
            series: const {},
            byKindDay: {
              'reading': {day: 20},
            },
          ),
        ),
      ],
    );
    addTearDown(own.dispose);
    final p = await own.read(mcpPreviewProvider)({McpCategory.education}, 7);
    expect(p.summary['metrics'], isEmpty);
  });
}
