// L2-018: a pattern one account hid on the insights screen is not hidden for
// the next account on the same device.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';
import 'package:lifeos/features/brain/insight_scan_runner.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/synthetic_ai_gateway.dart';

class _PremiumAll extends PremiumService {
  const _PremiumAll();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

class _Embedder implements BrainEmbedder {
  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) async => const [1.0, 0.0];
}

/// Sixteen days in which sleep and mood move together: one strong pattern.
Future<InMemoryBrainRepository> _cells(InMemorySemanticIndex index) async {
  final repo = InMemoryBrainRepository();
  const pattern = [6.0, 7.0, 8.0, 5.0, 9.0, 7.0];
  for (final kind in ['sleep', 'mood']) {
    for (var d = 1; d <= 16; d++) {
      final at = DateTime(2026, 5, d, 21);
      final cell = Cell(
        id: '$kind-$d',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.aiInferred,
        data: {'value': pattern[(d - 1) % 6]},
      );
      await repo.upsertCell(cell);
      await index.put(cell.id, const [1.0, 0.0]);
    }
  }
  return repo;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => ScopeService.setCurrentUserId(null));

  testWidgets('a hidden pattern comes back for the next account', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 7000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    ScopeService.setCurrentUserId('acct-a');
    final index = InMemorySemanticIndex();
    final repo = await _cells(index);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiGatewayClientProvider.overrideWithValue(
            syntheticAiGateway(enabled: false, result: (_) => ''),
          ),
          brainRepositoryProvider.overrideWithValue(repo),
          insightScanRunnerProvider.overrideWithValue(scanInsightsHere),
          semanticIndexProvider.overrideWithValue(index as SemanticIndex),
          brainEmbedderProvider.overrideWithValue(_Embedder()),
          premiumServiceProvider.overrideWithValue(const _PremiumAll()),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BrainInsightsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    const pattern = 'UYKU × RUH HÂLI';
    expect(find.text(pattern), findsOneWidget);

    await tester.tap(find.text(pattern));
    await tester.pump();
    await tester.tap(find.text('Yanlış · gizle'));
    await tester.pump();
    expect(find.text(pattern), findsNothing);

    ScopeService.setCurrentUserId('acct-b');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(pattern), findsOneWidget);
  });
}
