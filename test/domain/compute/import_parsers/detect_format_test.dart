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
    const content =
        'full_date,date,weekday,time,mood,activities,note_title,note\n2024-01-01,,,,good,,,';
    expect(detectFormat(content), 'daylio');
  });

  test('.zip dosya adıyla loopHabits algılanır', () {
    expect(detectFormat('', fileName: 'loop-export.zip'), 'loopHabits');
  });

  test('Habits.csv başlığı içeren "Date," içeriğiyle loopHabits algılanır', () {
    const content =
        'Date,Meditate,\nPosition,Name,Type,Question\n0,Meditate,0,?';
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

  // Mühür P1 regresyon kilidi: yakıt-bölümü OLMAYAN Drivvo dosyaları da
  // tanınmalı (İngilizce-2025 gerçek dosya yalnız ##Service içeriyordu ve
  // eski imza onu generic akışa düşürüyordu).
  test('yalnız ##Service içeren Drivvo dosyası tanınır (P1)', () {
    const content =
        '##Service\n'
        '"Odometer (mi)","Date","Total cost","Type of service",'
        '"Local service","Driver","Payment method","Notes"\n'
        '"64044.0","2025-12-22 13:02:01","40","Replace Tire",'
        '"Discount Tire","","",""';
    expect(detectFormat(content), 'drivvo');
  });

  test('yalnız tek-# #Despesa (PT gider) tanınır', () {
    const content =
        '#Despesa\n"Odo","Data","Custo","Tipo","Local","Notas"\n'
        '"1000","2024-05-01 10:00:00","50","Seguro","","Nota"';
    expect(detectFormat(content), 'drivvo');
  });

  test('veri hücresinde geçen "Service" kelimesi drivvo TETİKLEMEZ '
      '(satır-demirli desen)', () {
    const content = 'Date,Amount,Note\n2024-01-01,100,Service fee paid';
    expect(detectFormat(content), isNull);
  });

  test('Fuelio "## Vehicle" (boşluklu) hâlâ fuelio — drivvo değil', () {
    const content =
        '"## Vehicle"\n"Name"\n"Car"\n"## Log"\n'
        '"Data","Odo (km)"\n"2024-01-01","1000"';
    expect(detectFormat(content), 'fuelio');
  });
}
