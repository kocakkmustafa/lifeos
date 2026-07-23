// v2 L6 WP1 — detectFormat sözleşme testleri (T14).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/import_parsers/import_parsers.dart';

void main() {
  test('"## Vehicle" işaretiyle fuelio algılanır', () {
    const content = '"## Vehicle"\n"Name"\n"Car"';
    expect(detectFormat(content), 'fuelio');
  });

  test('yalnız "## Log" işaretiyle de fuelio algılanır', () {
    const content = '"## Log"\n"Data","Odo (km)"';
    expect(detectFormat(content), 'fuelio');
  });

  test('daylio header ile daylio algılanır', () {
    const content = 'full_date,date,weekday,time,mood,activities,note_title,note\n2024-01-01,,,,good,,,';
    expect(detectFormat(content), 'daylio');
  });

  test('.zip dosya adıyla loopHabits algılanır', () {
    expect(detectFormat('', fileName: 'loop-export.zip'), 'loopHabits');
  });

  test('Habits.csv başlığı içeren "Date," içeriğiyle loopHabits algılanır', () {
    const content = 'Date,Meditate,\nPosition,Name,Type,Question\n0,Meditate,0,?';
    expect(detectFormat(content), 'loopHabits');
  });

  test('##Refuelling ile drivvo TANINIR (parse edilmez)', () {
    const content = '##Refuelling\nsome,data';
    expect(detectFormat(content), 'drivvo');
  });

  test('#Reabastecimiento ile drivvo tanınır', () {
    const content = '#Reabastecimiento\nsome,data';
    expect(detectFormat(content), 'drivvo');
  });

  test('##Abastecimento ile drivvo tanınır', () {
    const content = '##Abastecimento\nsome,data';
    expect(detectFormat(content), 'drivvo');
  });

  test('tanınmayan içerik → null (generic akışı)', () {
    const content = 'Date,Amount\n2024-01-01,100';
    expect(detectFormat(content), isNull);
  });
}
