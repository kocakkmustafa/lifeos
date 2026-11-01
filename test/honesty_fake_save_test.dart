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
  r'ref\s*\.\s*read\s*\([^)]*[Pp]rovider|ref\s*\.\s*read\s*\([^)]*Service|Repository\b|'
  r'\.into\(\s*_?\w*db|HiveService\.|\bawait\s+_?db\.|\.notifier\)\.|'
  r'\bawait\s+SecureWipeService\s*\.\s*wipeAllData\s*\(|'
  r'Service\)\.\w+\(',
);
final _saveMethod = RegExp(
  r'(?:Future<[^>]*>|void)\s+(_?\w*(?:[Ss]ave|[Ss]ubmit|[Cc]reate|[Aa]dd|'
  r'[Aa]pply|[Cc]onfirm)\w*)\s*\([^)]*\)\s*(?:async\s*)?\{',
);
final _healthWriteCall = RegExp(
  r'healthRepoV2Provider\s*\)\s*\.\s*(save\w+)\s*\(',
);

/// Doğrulanarak elenmiş meşru desenler: başarı/uyarı mesajı gösterir ama
/// kalıcılık başka katmandadır (sonucu çağırana döndürme, controller, auth).
const _allowlist = <String>{
  'lib/features/routines/widgets/value_checkin_sheet.dart', // Navigator.pop ile sonuç döner
  'lib/features/archive_center/archive_center_screen.dart', // controller.notifier
  'lib/features/auth/reset_password_screen.dart', //          Supabase auth
  'lib/features/today/widgets/capture_bar.dart', //           onay sheet + provider
  'lib/features/life/screens/gratitude_journal_screen.dart', // secure storage
  // v2 L-051: `_LogSheetBody._handleSave` snackbar'ı gösterir ama kalıcılık
  // ZORUNLU `onSave` geri çağrısındadır (aynı dosyadaki dört `show*LogSheet`
  // fonksiyonu). Tarama bu dolaylılığı göremiyor. Dosya denetimsiz KALMIYOR:
  // aşağıdaki ikinci test her sheet açıcısının gerçekten yazdığını sınar.
  'lib/features/health/widgets/health_log_sheets.dart',
};

String _stripComments(String src) =>
    src.split('\n').where((l) => !l.trimLeft().startsWith('//')).join('\n');

void main() {
  test(
    'awaited recovery wipe is persistence, a name or callback reference is not',
    () {
      for (final source in [
        'await SecureWipeService.wipeAllData();',
        'await SecureWipeService\n .wipeAllData(\n);',
      ]) {
        expect(_persist.hasMatch(source), isTrue);
      }
      for (final source in [
        'SecureWipeService.wipeAllData();',
        'await SecureWipeService.wipeAllData;',
        'await SecureWipeService.checkAndResumeWipe();',
        'showSnackBar(genericError);',
      ]) {
        expect(_persist.hasMatch(source), isFalse);
      }
    },
  );

  test(
    'health write guard accepts formatting but still requires a save call',
    () {
      for (final source in [
        'ref.read(healthRepoV2Provider).saveWorkout(record);',
        'ref\n .read(healthRepoV2Provider)\n .saveCardioSession(\n record,\n );',
        'ref.read(healthRepoV2Provider ). saveNutritionRecord (record);',
      ]) {
        expect(_healthWriteCall.hasMatch(source), isTrue);
      }
      for (final source in [
        'ref.read(healthRepoV2Provider);',
        'ref.read(healthRepoV2Provider).readWorkouts();',
        'ref.read(otherProvider).saveWorkout(record);',
        'showSnackBar(savedMessage);',
      ]) {
        expect(_healthWriteCall.hasMatch(source), isFalse);
      }
    },
  );
  test('kalıcılık taraması formatlı provider çağrılarını da tanır', () {
    for (final source in [
      'await ref.read(journalProvider.notifier).addEntry(entry);',
      'await ref\n  .read(journalProvider.notifier)\n  .addEntry(entry);',
      'await ref\n  .read(appearancePreferencesProvider.notifier)\n  .update(reduceGlass: true);',
    ]) {
      expect(_persist.hasMatch(source), isTrue);
    }
    expect(_persist.hasMatch('setState(() => items.add(entry));'), isFalse);
    expect(_persist.hasMatch('showSnackBar(savedMessage);'), isFalse);
  });
  test('başarı mesajı gösteren save/create metodu gerçekten yazmalı', () {
    final offenders = <String>[];

    for (final f
        in Directory('lib/features')
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
            )) {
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

    expect(
      offenders,
      isEmpty,
      reason:
          'Bu metotlar kullanıcıya sonuç bildiriyor ama kalıcı yazım '
          'içermiyor. Gerçekten yazın ya da mesajı kaldırın:\n'
          '${offenders.join('\n')}',
    );
  });

  // ── Dar kapı: her kayıt sheet'i GERÇEKTEN yazmalı ──────────────────────
  //
  // Yukarıdaki genel tarama `health_log_sheets.dart`'ı allowlist'te bıraktı
  // (snackbar ile yazım arasında bir geri çağrı indirekliği var). Bu test o
  // boşluğu daha DAR bir kuralla kapatır: dosyadaki her `show*LogSheet`
  // fonksiyonunun gövdesi bir depo yazımı içermek ZORUNDA. Yeni bir sheet
  // eklenip yazımı unutulursa burada kırılır.
  test('her show*LogSheet gövdesi gerçek bir depo yazımı içerir', () {
    const path = 'lib/features/health/widgets/health_log_sheets.dart';
    final src = _stripComments(File(path).readAsStringSync());

    final opener = RegExp(r'Future<void>\s+(show\w*LogSheet)\s*\(');
    final matches = opener.allMatches(src).toList();
    expect(matches, isNotEmpty, reason: 'sheet açıcısı bulunamadı: $path');

    final offenders = <String>[];

    for (var i = 0; i < matches.length; i++) {
      final start = matches[i].end;
      final end = i + 1 < matches.length ? matches[i + 1].start : src.length;
      final body = src.substring(start, end);
      if (!_healthWriteCall.hasMatch(body)) {
        offenders.add(matches[i].group(1)!);
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Bu sheet\'ler kayıt vaat ediyor ama hiçbir şey yazmıyor: '
          '${offenders.join(', ')}',
    );
  });
}
