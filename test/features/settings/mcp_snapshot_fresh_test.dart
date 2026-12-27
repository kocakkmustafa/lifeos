// L2-167: the summary is made from the records as they are now, not from a
// view kept since an earlier read.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';

class _Repo implements BrainRepository {
  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

String _today() => DateTime.now().toIso8601String().substring(0, 10);

void main() {
  test('a record removed since the last read is not in the summary', () async {
    var mood = <String, double>{_today(): 4};
    final c = ProviderContainer(
      overrides: [
        brainRepositoryProvider.overrideWithValue(_Repo()),
        brainCrossMetricInsightsProvider.overrideWith(
          (ref) async => BrainInsightsView(
            insights: const [],
            labels: const {'screen_time': 'Screen time'},
            domains: const {'screen_time': LifeDomain.life},
            series: const {},
            byKindDay: {'screen_time': mood},
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    // The view is read once, as the brain screen does.
    await c.read(brainCrossMetricInsightsProvider.future);
    mood = {};
    final summary = await c.read(mcpSnapshotSourceProvider)({
      McpCategory.life,
    }, 7);
    expect(summary['metrics'], isEmpty);
  });
}
