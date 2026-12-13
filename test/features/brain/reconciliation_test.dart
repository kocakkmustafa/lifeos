import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/cell.dart' show Provenance;
import 'package:lifeos/features/brain/domain/reconciliation.dart';

void main() {
  final morning = DateTime(2026, 5, 31, 9);
  final noon = DateTime(2026, 5, 31, 13);
  final evening = DateTime(2026, 5, 31, 22);

  group('reconcileMetric — toplam vs artımlı (çift sayma yok)', () {
    test('KANONİK: gün içi 2L (artımlı) + Z-rapor 3L (toplam) → 3L, +1L', () {
      final r = reconcileMetric([
        MetricObservation(
          value: 2,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: noon,
        ),
        MetricObservation(
          value: 3,
          kind: ObservationKind.total,
          provenance: Provenance.aiInferred, // akşam sesli Z-raporu
          at: evening,
        ),
      ]);

      expect(r.value, 3); // toplam esas; 2+3=5 DEĞİL
      expect(r.needsConfirmation, isFalse);
      expect(r.reasoning, contains('+1'));
    });

    test('yalnız artımlılar toplanır', () {
      final r = reconcileMetric([
        MetricObservation(
          value: 1,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: morning,
        ),
        MetricObservation(
          value: 1.5,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: noon,
        ),
      ]);
      expect(r.value, 2.5);
      expect(r.needsConfirmation, isFalse);
    });

    test('toplam < artımlı-toplam → ÇAKIŞMA, kullanıcı onayı', () {
      final r = reconcileMetric([
        MetricObservation(
          value: 3,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: morning,
        ),
        MetricObservation(
          value: 2,
          kind: ObservationKind.total,
          provenance: Provenance.aiInferred,
          at: evening,
        ),
      ]);
      expect(r.needsConfirmation, isTrue);
    });

    test('survivorship: manuel-onaylı toplam, ses-toplamı yener', () {
      final r = reconcileMetric([
        MetricObservation(
          value: 2,
          kind: ObservationKind.total,
          provenance: Provenance.aiInferred, // ses
          at: noon,
        ),
        MetricObservation(
          value: 3,
          kind: ObservationKind.total,
          provenance: Provenance.userStated, // manuel onay (daha yetkili)
          at: morning,
        ),
      ]);
      expect(r.value, 3); // daha erken olsa da manuel kazanır
      expect(r.needsConfirmation, isFalse);
    });

    test('temkinli dedup: 60sn içinde birebir aynı = tek olay', () {
      final r = reconcileMetric([
        MetricObservation(
          value: 2,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: noon,
        ),
        MetricObservation(
          value: 2,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: noon.add(const Duration(seconds: 20)),
        ),
      ]);
      expect(r.value, 2); // 4 DEĞİL — çift kayıt elendi
    });

    test('aynı değer ama pencere dışında = iki ayrı olay (deduplenmez)', () {
      final r = reconcileMetric([
        MetricObservation(
          value: 2,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: morning,
        ),
        MetricObservation(
          value: 2,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: evening,
        ), // saatler sonra
      ]);
      expect(r.value, 4);
    });

    test('boş giriş → 0, onay gerekmez', () {
      final r = reconcileMetric(const []);
      expect(r.value, 0);
      expect(r.needsConfirmation, isFalse);
    });

    test('audit izi her zaman dolu (geri-alma/şeffaflık)', () {
      final r = reconcileMetric([
        MetricObservation(
          value: 2,
          kind: ObservationKind.increment,
          provenance: Provenance.userStated,
          at: noon,
        ),
        MetricObservation(
          value: 3,
          kind: ObservationKind.total,
          provenance: Provenance.aiInferred,
          at: evening,
        ),
      ]);
      expect(r.audit, isNotEmpty);
    });
  });
}
