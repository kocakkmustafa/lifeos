// LIFE-246: doktor raporu PDF'i yalnız geçerli hesabın sağlık günlüğünden
// üretilir; aynı cihazda önceki hesabın kayıtları rapora girmez.
// Kanıt PDF'in kendisinden: sıkıştırılmış içerik akışları açılıp metin aranır.
// Gömülü yazı tipi glif kimliğiyle yazdığı için testte yazı tipi varlığı
// yüklenmez; servis bilinçli yedeği olan Helvetica'ya düşer ve metin düz
// yazılır (hangi kayıtların rapora girdiği yazı tipinden bağımsızdır).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/export/doctor_report_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';

String _daysAgo(int n) =>
    DateTime.now().subtract(Duration(days: n)).toIso8601String().split('T')[0];

/// PDF'teki yazılar: yalnız dizgi sabitleri `( … )`, çizim koordinatları (ör.
/// `53.3`) aramayı bozmasın. Akışlar açılarak, aralarındaki nesneler olduğu
/// gibi okunur; her parça ayrı aranır. Sıkıştırılmış baytlar yazı değildir:
/// içlerindeki bir `(`, rastgele belge kimliğine kadar uzanan sahte bir dizgi
/// açabilir.
String _pdfText(Uint8List bytes) {
  final raw = latin1.decode(bytes);
  final parts = <String>[];
  var from = 0;
  while (true) {
    final s = raw.indexOf('stream', from);
    if (s < 0) break;
    parts.add(raw.substring(from, s));
    var start = s + 'stream'.length;
    if (raw.startsWith('\r\n', start)) {
      start += 2;
    } else if (raw.startsWith('\n', start)) {
      start += 1;
    }
    final e = raw.indexOf('endstream', start);
    if (e < 0) fail('Kapanmayan PDF akışı');
    try {
      parts.add(
        latin1.decode(
          const ZLibDecoder().decodeBytes(bytes.sublist(start, e)),
          allowInvalid: true,
        ),
      );
    } catch (_) {
      parts.add(raw.substring(start, e)); // sıkıştırılmamış akış
    }
    from = e + 'endstream'.length;
  }
  parts.add(raw.substring(from));
  final literal = RegExp(r'\(((?:\\.|[^\\)])*)\)');
  return parts
      .expand((part) => literal.allMatches(part))
      .map((m) => m.group(1))
      .join('\n');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final key = List<int>.generate(32, (i) => (i * 13 + 1) % 256);

  final dayA = _daysAgo(3);
  final dayB = _daysAgo(2);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_246_pdf_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    HealthEntryStore.debugReset();
    await HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(key));
    // Yazı tipi varlığı yok → Helvetica yedeği (düz metin).
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (_) async => null);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test("önceki hesabın sağlık günlüğü yeni hesabın doktor raporu PDF'ine "
      'girmiyor', () async {
    // Önceki hesap (A) aynı cihazda sağlık günlüğü tuttu, sonra çıktı.
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(dayA, {
      'dateKey': dayA,
      'sleepHours': 3.3,
      'waterMl': 1111,
    });
    // Yeni hesap (B) girer ve kendi günlüğünü tutar.
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.writeHealthEntry(dayB, {
      'dateKey': dayB,
      'sleepHours': 7.7,
      'waterMl': 2222,
    });

    final pdf = await const DoctorReportService().buildHealthReport(days: 30);
    final text = _pdfText(pdf);

    // Olumlu denetim: B'nin kaydı PDF'te okunur (yöntem gerçekten çalışıyor).
    expect(text, contains(dayB));
    expect(text, contains('2222'));
    expect(text, contains('7.7'));
    // A'nın kaydı PDF'e girmez (tarih, uyku, su; ortalamalar da yalnız B).
    expect(text, isNot(contains(dayA)));
    expect(text, isNot(contains('1111')));
    expect(text, isNot(contains('3.3')));
    expect(text, isNot(contains('5.5')), reason: '(3.3+7.7)/2 ortalaması');
    expect(text, isNot(contains('1667')), reason: '(1111+2222)/2 ortalaması');
  });
}
