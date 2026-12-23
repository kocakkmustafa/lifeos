import 'package:flutter_test/flutter_test.dart';
import '../../support/capture_base_measurement.dart';
void main() {
  test('dbg', () {
    final all = loadBaseExamples('test/fixtures/capture/base_measurement.json');
    final r = measureBase(all.where((e) => e.part == 'fresh5'));
    print(r.total);
    r.wrong.forEach(print);
  });
}
