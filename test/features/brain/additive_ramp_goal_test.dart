import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/additive_ramp_goal.dart';

void main() {
  group('additive ramp goal — nextTarget', () {
    test('başarı + cap-altı → advance, step kadar artar', () {
      final d = nextTarget(
        current: 100,
        achieved: true,
        cap: 200,
        step: 20,
      );
      expect(d.action, RampAction.advance);
      expect(d.target, 120);
      expect(d.note, isNotEmpty);
    });

    test('başarı + cap-üstü → cap değerinde sabitlenir (advance)', () {
      // current + step = 195, cap = 180 → cap'e kırpılır.
      final d = nextTarget(
        current: 175,
        achieved: true,
        cap: 180,
        step: 20,
      );
      expect(d.action, RampAction.advance);
      expect(d.target, 180);
    });

    test('başarı tam cap sınırına denk gelirse cap döner', () {
      final d = nextTarget(
        current: 160,
        achieved: true,
        cap: 180,
        step: 20,
      );
      expect(d.action, RampAction.advance);
      expect(d.target, 180);
    });

    test('kaçır + stagnationCount>=2 → breakdown, hedef korunur', () {
      final d = nextTarget(
        current: 120,
        achieved: false,
        cap: 200,
        stagnationCount: 2,
        recent: const [90, 80, 70], // recent olsa bile breakdown önceliklidir
      );
      expect(d.action, RampAction.breakdown);
      expect(d.target, 120);
    });

    test('kaçır + yüksek stagnasyon (3) yine breakdown', () {
      final d = nextTarget(
        current: 150,
        achieved: false,
        cap: 300,
        stagnationCount: 3,
      );
      expect(d.action, RampAction.breakdown);
      expect(d.target, 150);
    });

    test('kaçır + recent dolu → percentileFloor (~60. persentil)', () {
      // sıralı: [40,50,60,70,80,90,100,110,120,130], n=10
      // rank = ceil(0.60 * 10) = 6 → 0-tabanlı index 5 → 90.
      final d = nextTarget(
        current: 200,
        achieved: false,
        cap: 300,
        recent: const [80, 50, 120, 40, 100, 60, 130, 70, 110, 90],
        stagnationCount: 1,
      );
      expect(d.action, RampAction.percentileFloor);
      expect(d.target, 90);
    });

    test('kaçır + tek elemanlı recent → o değeri taban yapar', () {
      final d = nextTarget(
        current: 200,
        achieved: false,
        cap: 300,
        recent: const [55],
      );
      expect(d.action, RampAction.percentileFloor);
      expect(d.target, 55);
    });

    test('kaçır + recent boş → hold, hedef olduğu yerde kalır', () {
      final d = nextTarget(
        current: 100,
        achieved: false,
        cap: 200,
      );
      expect(d.action, RampAction.hold);
      expect(d.target, 100);
    });

    test('default step (20) uygulanır', () {
      final d = nextTarget(current: 30, achieved: true, cap: 1000);
      expect(d.target, 50);
      expect(d.action, RampAction.advance);
    });

    test('breakdown önceliği percentileFloor ve hold önüne geçer', () {
      // stagnasyon eşiği tetiklenince recent yoksa bile breakdown beklenir.
      final d = nextTarget(
        current: 90,
        achieved: false,
        cap: 200,
        stagnationCount: 5,
      );
      expect(d.action, RampAction.breakdown);
      expect(d.target, 90);
    });

    test('tüm note alanları Türkçe ve dolu', () {
      final advance = nextTarget(current: 10, achieved: true, cap: 100);
      final hold = nextTarget(current: 10, achieved: false, cap: 100);
      final floor = nextTarget(
        current: 10,
        achieved: false,
        cap: 100,
        recent: const [5, 6, 7],
      );
      final breakdown = nextTarget(
        current: 10,
        achieved: false,
        cap: 100,
        stagnationCount: 2,
      );
      for (final d in [advance, hold, floor, breakdown]) {
        expect(d.note.trim(), isNotEmpty);
      }
    });
  });
}
