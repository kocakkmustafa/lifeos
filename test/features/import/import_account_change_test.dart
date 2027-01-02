// The account that started an import stays the only one it writes for, also
// when it changes while the health question is open. All data is invented.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';

class _Sinks implements ImportSinks, ImportFinanceBatchSink {
  int batches = 0;
  @override
  Future<void> addFinanceBatch(
    String id,
    List<ImportFinanceLine> lines,
  ) async => batches++;
  @override
  dynamic noSuchMethod(Invocation i) => Future<void>.value();
}

class _Dedup implements ImportDedupSource {
  @override
  dynamic noSuchMethod(Invocation i) => Future.value(false);
}

/// Answers "not now"; [onAsk] runs while the question is open.
class _Gate implements HealthValueGate {
  _Gate(this.onAsk);
  final void Function() onAsk;
  @override
  bool allows(String scope) => false;
  @override
  Future<bool> ask(String scope) async {
    onAsk();
    return false;
  }
}

void main() {
  setUp(() => ScopeService.setCurrentUserId('first'));
  tearDown(() {
    HealthValueConsent.gate = null;
    ScopeService.setCurrentUserId(null);
  });

  final plan = ImportPlan([
    ImportPlanItem(
      row: ImportRow(
        kind: ImportRowKind.financeExpense,
        date: DateTime(2026, 7, 20),
        sourceLine: 1,
        amount: 150,
        category: 'market',
      ),
      decision: ImportRowDecision.apply,
    ),
    ImportPlanItem(
      row: ImportRow(
        kind: ImportRowKind.mood,
        date: DateTime(2026, 7, 20),
        sourceLine: 2,
        mood: 4,
      ),
      decision: ImportRowDecision.apply,
    ),
  ]);

  test('the account stays: the money rows are written', () async {
    HealthValueConsent.gate = _Gate(() {});
    final sinks = _Sinks();
    await ImportApplyService(sinks, _Dedup()).apply(plan);
    expect(sinks.batches, 1);
  });

  test(
    'the account changes while the question is open: nothing is written',
    () async {
      HealthValueConsent.gate = _Gate(
        () => ScopeService.setCurrentUserId('second'),
      );
      final sinks = _Sinks();
      await expectLater(
        ImportApplyService(sinks, _Dedup()).apply(plan),
        throwsA(isA<ImportAccountChanged>()),
      );
      expect(sinks.batches, 0);
    },
  );
}
