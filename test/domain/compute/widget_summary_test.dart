// v2 L9.2 — ana ekran widget özet satırının SAF Dart üretimi. Widget native
// (Kotlin RemoteViews) render edildiği için AppLocalizations kullanılamaz;
// Bu testler mevcut TR/EN biçimini ve desteklenmeyen dilin EN fallback
// davranışını korur. Altı yeni dilin kontratı ayrı aday testtedir.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/widget_summary.dart';

void main() {
  group('widgetSummaryLine', () {
    test('TR biçimi: "Bugün X/Y rutin"', () {
      expect(
        widgetSummaryLine(done: 3, planned: 5, localeCode: 'tr'),
        'Bugün 3/5 rutin',
      );
    });

    test('EN biçimi: "Today X/Y routines"', () {
      expect(
        widgetSummaryLine(done: 3, planned: 5, localeCode: 'en'),
        'Today 3/5 routines',
      );
    });

    test('desteklenmeyen dil (zh) EN\'e düşer', () {
      expect(
        widgetSummaryLine(done: 2, planned: 4, localeCode: 'zh'),
        'Today 2/4 routines',
      );
    });

    test('tüm rutinler tamamlandığında da aynı biçim (X == Y)', () {
      expect(
        widgetSummaryLine(done: 5, planned: 5, localeCode: 'tr'),
        'Bugün 5/5 rutin',
      );
    });

    test('done=0 iken de biçim korunur (henüz hiçbiri tamamlanmadı)', () {
      expect(
        widgetSummaryLine(done: 0, planned: 5, localeCode: 'en'),
        'Today 0/5 routines',
      );
    });
  });

  group('widgetEmptyLine', () {
    test('TR boş-durum metni', () {
      expect(widgetEmptyLine('tr'), 'Bugün planlı rutin yok');
    });

    test('EN boş-durum metni', () {
      expect(widgetEmptyLine('en'), 'No routines planned today');
    });

    test('desteklenmeyen dil (zh) EN\'e düşer', () {
      expect(widgetEmptyLine('zh'), 'No routines planned today');
    });
  });
}
