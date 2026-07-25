// KAPI: "başarı mesajı gösteren her ekran GERÇEKTEN yazmalı".
//
// 2026-07-25 canlı UI turunda İKİ ekran kullanıcıya kaydedildi diyip hiçbir
// şey yazmıyordu:
//  · Profil (Ben→Kimliğin): `// Simulate save` + 600 ms sahte gecikme +
//    "Profil güncellendi" — gerçek boy/kilo/kan grubu/kronik hastalık uçuyordu.
//  · Hedef oluşturma: hedefi yalnız widget state'ine ekleyip "Hedef
//    oluşturuldu" diyordu; ekran kapanınca yok oluyordu.
//
// Bu kontrol `tool/honesty_check.sh`'a metin taraması olarak konmadı: oradaki
// tek ipucu bir YORUM satırıydı ("// Simulate save") ve düzeltmenin tarihsel
// açıklaması da aynı metni içeriyor → metin taraması kendi dokümantasyonuna
// takılıyor. Burada YORUMLAR SOYULUP kod yapısına bakılır.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Gerçek kalıcılık işaretleri (yerel liste `.insert` gibi işlemler HARİÇ).
final _persist = RegExp(
  r'ref\.read\([^)]*[Pp]rovider|ref\.read\([^)]*Service|Repository\b|'
  r'\.into\(\s*_?\w*db|HiveService\.|\bawait\s+_?db\.|\.notifier\)\.|'
  r'Service\)\.\w+\(',
);
final _saveMethod = RegExp(
  r'(?:Future<[^>]*>|void)\s+(_?\w*(?:[Ss]ave|[Ss]ubmit|[Cc]reate|[Aa]dd|'
  r'[Aa]pply|[Cc]onfirm)\w*)\s*\([^)]*\)\s*(?:async\s*)?\{',
);

/// Doğrulanarak elenmiş meşru desenler: başarı/uyarı mesajı gösterir ama
/// kalıcılık başka katmandadır (sonucu çağırana döndürme, controller, auth).
const _allowlist = <String>{
  'lib/features/routines/widgets/value_checkin_sheet.dart', // Navigator.pop ile sonuç döner
  'lib/features/archive_center/archive_center_screen.dart', // controller.notifier
  'lib/features/auth/reset_password_screen.dart', //          Supabase auth
  'lib/features/today/widgets/capture_bar.dart', //           onay sheet + provider
  'lib/features/life/screens/gratitude_journal_screen.dart', // secure storage
};

String _stripComments(String src) => src
    .split('\n')
    .where((l) => !l.trimLeft().startsWith('//'))
    .join('\n');

void main() {
  test('başarı mesajı gösteren save/create metodu gerçekten yazmalı', () {
    final offenders = <String>[];

    for (final f in Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))) {
      final rel = f.path;
      if (_allowlist.any(rel.endsWith)) continue;

      final src = _stripComments(f.readAsStringSync());
      for (final m in _saveMethod.allMatches(src)) {
        var depth = 1;
        var i = m.end;
        while (i < src.length && depth > 0) {
          if (src[i] == '{') depth++;
          if (src[i] == '}') depth--;
          i++;
        }
        final body = src.substring(m.end, i);
        if (body.contains('showSnackBar') && !_persist.hasMatch(body)) {
          offenders.add('$rel → ${m.group(1)}');
        }
      }
    }

    expect(offenders, isEmpty,
        reason: 'Bu metotlar kullanıcıya sonuç bildiriyor ama kalıcı yazım '
            'içermiyor. Gerçekten yazın ya da mesajı kaldırın:\n'
            '${offenders.join('\n')}');
  });
}
