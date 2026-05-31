import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';

void main() {
  group('pearson korelasyon adayı', () {
    test('mükemmel pozitif ilişki → r≈1, strong', () {
      // y = 2x + 1: tam doğrusal pozitif.
      final xs = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0];
      final ys = [3.0, 5.0, 7.0, 9.0, 11.0, 13.0];

      final result = pearson(xs, ys);

      expect(result.r, closeTo(1.0, 1e-9));
      expect(result.verdict, CorrelationVerdict.strong);
      expect(result.n, 6);
      expect(result.note, contains('korelasyon ≠ nedensellik'));
    });

    test('mükemmel negatif ilişki → r≈-1, strong', () {
      // y = -3x + 20: tam doğrusal negatif.
      final xs = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0];
      final ys = [17.0, 14.0, 11.0, 8.0, 5.0, 2.0];

      final result = pearson(xs, ys);

      expect(result.r, closeTo(-1.0, 1e-9));
      expect(result.verdict, CorrelationVerdict.strong);
      expect(result.note, contains('ters yönde'));
      expect(result.note, contains('korelasyon ≠ nedensellik'));
    });

    test('korelasyonsuz seri → weak', () {
      // Kasıtlı olarak ilişkisiz değerler (|r| < 0.6).
      final xs = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0];
      final ys = [5.0, 1.0, 6.0, 2.0, 4.0, 3.0];

      final result = pearson(xs, ys);

      expect(result.r.abs(), lessThan(0.6));
      expect(result.verdict, CorrelationVerdict.weak);
      expect(result.note, contains('korelasyon ≠ nedensellik'));
    });

    test('n < minN (varsayılan 5) → insufficient, r=0', () {
      final xs = [1.0, 2.0, 3.0, 4.0];
      final ys = [2.0, 4.0, 6.0, 8.0];

      final result = pearson(xs, ys);

      expect(result.verdict, CorrelationVerdict.insufficient);
      expect(result.r, 0);
      expect(result.n, 4);
      expect(result.note, contains('Yetersiz veri'));
      expect(result.note, contains('korelasyon ≠ nedensellik'));
    });

    test('farklı uzunluktaki seriler → insufficient, r=0, n=0', () {
      final xs = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0];
      final ys = [2.0, 4.0, 6.0];

      final result = pearson(xs, ys);

      expect(result.verdict, CorrelationVerdict.insufficient);
      expect(result.r, 0);
      expect(result.n, 0);
      expect(result.note, contains('farklı uzunlukta'));
      expect(result.note, contains('korelasyon ≠ nedensellik'));
    });

    test('candidate aralığı (0.6 ≤ |r| < 0.85)', () {
      // r yaklaşık 0.74 olacak şekilde tasarlanmış seri.
      final xs = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0];
      final ys = [2.0, 1.0, 4.0, 3.0, 6.0, 7.0, 5.0];

      final result = pearson(xs, ys);

      expect(result.r.abs(), greaterThanOrEqualTo(0.6));
      expect(result.r.abs(), lessThan(0.85));
      expect(result.verdict, CorrelationVerdict.candidate);
      expect(result.note, contains('aday düzeyinde'));
      expect(result.note, contains('korelasyon ≠ nedensellik'));
    });

    test('sabit seri (std-sapma 0) → insufficient', () {
      final xs = [5.0, 5.0, 5.0, 5.0, 5.0, 5.0];
      final ys = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0];

      final result = pearson(xs, ys);

      expect(result.verdict, CorrelationVerdict.insufficient);
      expect(result.r, 0);
      expect(result.note, contains('sabit'));
    });

    test('boş seriler → insufficient', () {
      final result = pearson(<double>[], <double>[]);

      expect(result.verdict, CorrelationVerdict.insufficient);
      expect(result.r, 0);
      expect(result.n, 0);
    });
  });
}
