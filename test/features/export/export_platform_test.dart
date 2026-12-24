// P0 REGRESYON (DEFTER L-025): dışa aktarma iOS/Android'de ÇALIŞMALI.
//
// 2026-07-25 paralel taramasında bulundu: `_exportPath` yalnız macOS'ta yol
// üretiyordu ve mobilde `throw StateError('Export not supported')`
// çalışıyordu — yani uygulamanın GERÇEKTEN yayınlandığı iki platformda da
// Pro'ya para ödenen özellik her denemede hata veriyordu. Üstelik
// your_data ekranının "kilitlenme yok, verini dışa aktar" anlatısı CTA'yı
// bu kırık ekrana veriyordu.
//
// Karar: iOS/Android'de gerçekten çalıştır → dosya sistem paylaşım
// sayfasıyla sunulur (`Printing.sharePdf`, doktor raporunda zaten kullanılan
// ve "cihazdan hiçbir şey çıkmaz" diye onaylanmış desen).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final src = File(
    'lib/features/export/presentation/export_providers.dart',
  ).readAsLinesSync().where((l) => !l.trimLeft().startsWith('//')).join('\n');

  test('REGRESYON: mobilde "desteklenmiyor" diye hata fırlatılmaz', () {
    expect(
      src.contains("StateError('Export not supported')"),
      isFalse,
      reason:
          'iOS/Android canlı platformlar — hata fırlatmak yerine '
          'paylaşım sayfası açılmalı',
    );
  });

  test('mobil yol paylaşım sayfasına bağlı', () {
    expect(
      src.contains('Printing.sharePdf'),
      isTrue,
      reason:
          'kullanıcı-görünür dizin olmayan platformlarda dosya '
          'paylaşım sayfasıyla sunulur',
    );
  });

  test('REGRESYON: başarı sinyali dosya YOLUNDAN ayrı', () {
    expect(
      src.contains('Future<bool> exportToFile('),
      isTrue,
      reason:
          'mobilde yol null olur; yol=null başarısızlık sayılırsa '
          'kullanıcı başarılı paylaşımdan sonra "başarısız" mesajı görür',
    );
    final screen = File(
      'lib/features/export/export_screen.dart',
    ).readAsStringSync();
    expect(
      screen.contains('if (path == null) {'),
      isFalse,
      reason: 'ekran artık yol yerine başarı bayrağına bakmalı',
    );
  });
}
