// LIFE-093 — telefonda yapay zekâ modeli yok: çevrimdışıyken basit kayıt
// KURAL TABANLI ayrıştırıcıyla yazılır. Ağ geçidi, gömme ve model çağrısı
// olmadan metin → ayrıştırma → onaylı yazım → beyin hücresi zinciri çalışır.
//
// Kapsam (dürüst): sahte sink'ler yalnız yönlendirmeyi doğrular; beyin
// katmanı GERÇEK BrainService + bellek içi depodur (varsayılan gömme boş).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

class _Call {
  const _Call(this.sink, this.type, this.amount);
  final String sink;
  final String type;
  final double amount;
}

/// Sahte sink'ler; beyin köprüsü GERÇEK BrainService'e yazar.
class _OfflineSinks implements QuickCaptureSinks {
  _OfflineSinks(this.brain);
  final BrainService brain;
  final List<_Call> calls = [];

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async => calls.add(_Call('finance', type, amount));

  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async {
    await addFinance('expense', amount, note, date);
    await brainIngest(CaptureType.expense, amount, date);
  }

  @override
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  ) async => calls.add(_Call('health', trackerType, value));

  @override
  Future<void> setMood(int mood, DateTime date) async =>
      calls.add(_Call('mood', 'mood', mood.toDouble()));

  @override
  Future<void> brainIngest(
    CaptureType type,
    double amount,
    DateTime date,
  ) async {
    final cell = Cell(
      id: 'offline:${type.name}:${date.toIso8601String()}',
      family: CellFamily.measurement,
      domain: type == CaptureType.expense
          ? LifeDomain.finance
          : LifeDomain.health,
      kind: type.name,
      label: type.name,
      occurredAt: date,
      recordedAt: date,
      provenance: Provenance.userStated,
      data: {'amount': amount},
    );
    await brain.repo.upsertCell(cell);
    // Gömme yok → bu çağrı sessizce atlar, akışı bozmaz.
    await brain.indexAndLink(cell);
  }
}

void main() {
  final day = DateTime(2026, 12, 3, 9);

  test(
    'metin → kural ayrıştırıcı → yazım: model ve ağ geçidi olmadan',
    () async {
      final brain = BrainService(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
      );
      expect(brain.gateway, isNull, reason: 'ağ geçidi yok = çevrimdışı');
      final sinks = _OfflineSinks(brain);

      final entries = parseQuickCapture('kahve 45 tl, 8 saat uyudum, su 500');
      expect(entries.map((e) => e.type), [
        CaptureType.expense,
        CaptureType.sleep,
        CaptureType.water,
      ]);

      // "tl" açık para birimi: profil para birimi (TRY) ile eşleşince yazılır.
      final written = await QuickCaptureApplyService(
        sinks,
      ).apply(entries, day, currencyCode: 'TRY');

      expect(written, 3);
      expect(sinks.calls.where((c) => c.sink == 'finance').single.amount, 45);
      expect(
        sinks.calls.where((c) => c.sink == 'health').map((c) => c.amount),
        containsAll(<double>[8 * 60, 500]),
        reason: 'uyku dakikaya çevrilir, su ml',
      );
      // Beyin hücreleri YAZILDI; gömme olmadığı için indeks boş kaldı.
      expect(await brain.repo.cellCount(), 3);
    },
  );

  test('anlaşılmayan parça uydurulmaz ve yazılmaz', () async {
    final brain = BrainService(
      repo: InMemoryBrainRepository(),
      index: InMemorySemanticIndex(),
    );
    final sinks = _OfflineSinks(brain);

    final entries = parseQuickCapture('su 500, bugün harikaydı');
    final written = await QuickCaptureApplyService(sinks).apply(entries, day);

    expect(written, 1, reason: 'yalnız anlaşılan "su 500" yazılır');
    expect(sinks.calls.map((c) => c.type).toSet(), isNot(contains('unknown')));
  });

  test('gateway yokken bulut gerektiren işlem dürüstçe kapalı', () async {
    final brain = BrainService(
      repo: InMemoryBrainRepository(),
      index: InMemorySemanticIndex(),
    );
    await expectLater(
      brain.ingestZReport('uyudum 8 saat', day: day),
      throwsA(
        isA<AiGatewayException>().having((e) => e.code, 'code', 'disabled'),
      ),
    );
  });
}
