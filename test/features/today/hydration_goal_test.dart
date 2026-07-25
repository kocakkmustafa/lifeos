// DEFTER L-019: günlük su hedefi kullanıcı ayarı, kalıcı, varsayılan 2500.
//
// 2026-07-25 canlı UI turu: onboarding "hedef 2.5 L" diyordu ama uygulama
// 3000 ml gösteriyordu; üstelik değer hiçbir ekrandan değiştirilemiyordu
// (`hydrationGoalMlProvider` ayarlanabilir görünüp kimse yazmıyordu ve
// hidrasyon VM'i computeHydration'ın sabit 3000 varsayılanını kullanıyordu).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/domain/services/today_compute_service.dart';

void main() {
  test('computeHydration verilen hedefi kullanır (sabit 3000 değil)', () {
    final r = TodayComputeService.computeHydration(entries: [], targetMl: 2500);
    expect(r.targetMl, 2500);
  });

  test('ilerleme hedefe göre hesaplanır', () {
    final r = TodayComputeService.computeHydration(entries: [], targetMl: 2000);
    expect(r.targetMl, 2000);
    expect(r.progress, 0);
  });
}
