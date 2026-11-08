// LIFE-P0-04b: odak alanı modeli — boş = boş küme, eski kayıt = boş, yalnız
// üç tür.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';

void main() {
  test('yalnız fatura, randevu ve garanti odak alanıdır', () {
    expect(
      {for (final a in TodayFocusArea.values) a.kind},
      {CandidateKind.bill, CandidateKind.appointment, CandidateKind.warranty},
    );
  });

  test('boş seçim boş odak türü kümesi verir', () {
    expect(focusKindsFromAreas(const {}), isEmpty);
    expect(focusKindsFromAreas({TodayFocusArea.bills}), {CandidateKind.bill});
  });

  test(
    'geri uyum: alan yok (null), liste değil ya da bilinmeyen kimlik → boş',
    () {
      expect(decodeTodayFocusAreas(null), isEmpty);
      expect(decodeTodayFocusAreas('bill'), isEmpty);
      expect(decodeTodayFocusAreas(const ['expense', 42, null]), isEmpty);
    },
  );

  test('kodla/çöz gidiş-dönüş kararlı sırayla; bilinmeyenler atılır', () {
    final all = TodayFocusArea.values.toSet();
    final encoded = encodeTodayFocusAreas(all);
    expect(encoded, ['bill', 'appointment', 'warranty']);
    expect(decodeTodayFocusAreas(encoded), all);
    expect(decodeTodayFocusAreas(const ['warranty', 'zzz']), {
      TodayFocusArea.warranties,
    });
    expect(encodeTodayFocusAreas(const {}), isEmpty);
  });
}
