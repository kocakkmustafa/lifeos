// v2 L2.4 — yeniden-aktivasyon zamanlama kuralı sözleşmesi.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/reengagement.dart';

void main() {
  final now = DateTime(2026, 7, 19, 10);

  test('aktif kullanıcı: son log yeniyse davet lastLog+7g anına kurulur', () {
    final last = DateTime(2026, 7, 17);
    expect(
      reengagementFireTime(now: now, lastLogDate: last),
      DateTime(2026, 7, 24),
    );
  });

  test('pasif dönüş: son log eskiyse davet now+7g (hemen bildirim YOK)', () {
    final last = DateTime(2026, 6, 1);
    expect(
      reengagementFireTime(now: now, lastLogDate: last),
      now.add(const Duration(days: 7)),
    );
  });

  test('hiç log yok: now+7g', () {
    expect(
      reengagementFireTime(now: now),
      now.add(const Duration(days: 7)),
    );
  });
}
