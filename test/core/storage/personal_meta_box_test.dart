// YENİ-10 dilim 6: `app_meta` kişisel anahtarları şifreli kutuya göçer.
// Kanıt ham disk baytlarıyla: düz metin dizgisi dosyada aranır.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/notification_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 13 + 5) % 256);
  const probe = 'KISISEL_PROBE_YENI10F';
  final personal = <String, dynamic>{
    'permaScores': {
      '2026-12-01': {'note': '${probe}_perma'},
    },
    'okrCycles': {
      'c1': {'title': '${probe}_okr'},
    },
    'habitLogs': {
      'h1': ['${probe}_habit'],
    },
    'reminders': [
      {'id': 'r1', 'title': '${probe}_rem'},
    ],
  };

  Future<void> boot() =>
      HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(testKey));

  bool rawContains(String box, String needle) {
    final f = File('${tempDir.path}/$box.hive');
    if (!f.existsSync()) return false;
    final bytes = f.readAsBytesSync();
    final p = utf8.encode(needle);
    for (var i = 0; i + p.length <= bytes.length; i++) {
      var ok = true;
      for (var j = 0; j < p.length; j++) {
        if (bytes[i + j] != p[j]) {
          ok = false;
          break;
        }
      }
      if (ok) return true;
    }
    return false;
  }

  Future<void> seedLegacy() async {
    await boot();
    await HiveService.writeAppMeta({...personal, 'reduceMotion': true});
  }

  bool metaHasPersonal() {
    final meta = HiveService.readAppMeta() ?? const {};
    return PersonalMetaBox.keys.any(meta.containsKey);
  }

  Future<void> migrateWith({Object? Function(String key)? readBack}) =>
      PersonalMetaBox.migrateLegacy(
        readMeta: HiveService.readAppMeta,
        writeMeta: HiveService.writeAppMeta,
        compactMeta: () async {},
        readBack: readBack,
      );

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10f_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
  });

  tearDown(() async {
    NotificationService.debugWriter = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test(
    '1 göç: eski düz değer yeni kutuda eşit, eski silindi, baytlar gitti',
    () async {
      await seedLegacy();
      expect(rawContains('app_meta', probe), isTrue, reason: 'ön koşul');
      await boot(); // yeniden başlatma → göç
      final read = PersonalMetaBox.read();
      for (final e in personal.entries) {
        expect(jsonEncode(read[e.key]), jsonEncode(e.value), reason: e.key);
      }
      expect(metaHasPersonal(), isFalse);
      expect(HiveService.readAppMeta()!['reduceMotion'], true); // düz kalan
      expect(
        Hive.box<dynamic>(PersonalMetaBox.boxName).length,
        personal.length,
      );
      await Hive.close();
      expect(rawContains('app_meta', probe), isFalse);
      expect(rawContains(PersonalMetaBox.boxName, probe), isFalse);
      expect(
        File('${tempDir.path}/${PersonalMetaBox.boxName}.hive').existsSync(),
        isTrue,
      );
    },
  );

  test(
    '2 yarıda kesilme: kopya var, eski duruyor → yeniden göç tamamlar',
    () async {
      await seedLegacy();
      final box = await EncryptedBoxOpener.open<dynamic>(
        PersonalMetaBox.boxName,
      );
      await box.put(
        'permaScores',
        personal['permaScores'],
      ); // yalnız biri kopyalı
      await box.flush();
      expect(metaHasPersonal(), isTrue);
      await boot();
      await boot(); // idempotent
      expect(metaHasPersonal(), isFalse);
      final read = PersonalMetaBox.read();
      for (final e in personal.entries) {
        expect(jsonEncode(read[e.key]), jsonEncode(e.value), reason: e.key);
      }
    },
  );

  test('3 doğrulama başarısızsa eski kopya SİLİNMEZ', () async {
    await seedLegacy();
    await migrateWith(readBack: (_) => null);
    for (final k in personal.keys) {
      expect(HiveService.readAppMeta()!.containsKey(k), isTrue, reason: k);
    }
    expect(rawContains('app_meta', probe), isTrue);
    await migrateWith(); // sonraki açılış: doğrulanır, silinir
    expect(metaHasPersonal(), isFalse);
  });

  test(
    '3a geri okuma boş olmayan ama FARKLI değer verirse eski silinmez',
    () async {
      await seedLegacy();
      await migrateWith(readBack: (_) => {'x': 'FARKLI'});
      for (final k in personal.keys) {
        expect(HiveService.readAppMeta()!.containsKey(k), isTrue, reason: k);
      }
      expect(rawContains('app_meta', probe), isTrue);
    },
  );

  test(
    '3b kutuda farklı değerli bayat kopya varsa eski düz değer silinmez',
    () async {
      await seedLegacy();
      final box = await EncryptedBoxOpener.open<dynamic>(
        PersonalMetaBox.boxName,
      );
      await box.put('okrCycles', {'c9': 'KUTUDAKI_FARKLI'});
      await box.flush();
      await boot(); // göç
      final meta = HiveService.readAppMeta()!;
      expect(meta.containsKey('okrCycles'), isTrue, reason: 'farklı → kalır');
      expect(jsonEncode(meta['okrCycles']), jsonEncode(personal['okrCycles']));
      // Eşit olanlar taşındı ve silindi.
      expect(meta.containsKey('permaScores'), isFalse);
      expect(meta.containsKey('habitLogs'), isFalse);
      // Kutudaki kazanır.
      expect(
        jsonEncode(PersonalMetaBox.read()['okrCycles']),
        contains('KUTUDAKI_FARKLI'),
      );
    },
  );

  test('3c anahtarsız açılış sonra anahtar hazır: göç tamamlanır', () async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await HiveService.initForTesting(tempDir.path);
    await HiveService.writeAppMeta({...personal});
    await HiveService.initForTesting(tempDir.path); // anahtarsız: göç yok
    expect(metaHasPersonal(), isTrue);
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
    await boot(); // anahtar hazır
    expect(metaHasPersonal(), isFalse);
    expect(
      jsonEncode(PersonalMetaBox.read()['okrCycles']),
      jsonEncode(personal['okrCycles']),
    );
  });

  test('4 anahtarsız: göç yok, veri yerinde, yazma fırlatır', () async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await HiveService.initForTesting(tempDir.path);
    await HiveService.writeAppMeta({...personal});
    await HiveService.initForTesting(tempDir.path);
    for (final k in personal.keys) {
      expect(HiveService.readAppMeta()!.containsKey(k), isTrue, reason: k);
    }
    expect(
      File('${tempDir.path}/${PersonalMetaBox.boxName}.hive').existsSync(),
      isFalse,
    );
    expect(
      jsonEncode(PersonalMetaBox.read()['okrCycles']),
      jsonEncode(personal['okrCycles']),
    ); // salt okuma geri düşme
    await expectLater(
      PersonalMetaBox.write({'okrCycles': <String, dynamic>{}}),
      throwsStateError,
    );
    expect(rawContains('app_meta', probe), isTrue);
  });

  test(
    '5 yazma/okuma yolu yeni kutuda; app_meta kişisel anahtar almaz',
    () async {
      await boot();
      await PersonalMetaBox.write({...personal, 'reduceMotion': true});
      expect(metaHasPersonal(), isFalse);
      expect(
        HiveService.readAppMeta()?.containsKey('reduceMotion'),
        isNot(true),
        reason: 'kişisel olmayan anahtar kutuya da yazılmaz',
      );
      NotificationService.addReminder(
        const ScheduledReminder(
          id: 'r9',
          title: '${probe}_svc',
          category: 'custom',
          hour: 8,
          minute: 0,
        ),
      );
      // addReminder kaydı zincirde yapar; bitsin (kutu kapanmadan).
      await NotificationService.settled;
      expect(metaHasPersonal(), isFalse);
      expect(jsonEncode(PersonalMetaBox.read()['reminders']), contains('r9'));
      await Hive.close();
      expect(rawContains('app_meta', probe), isFalse);
      expect(rawContains(PersonalMetaBox.boxName, probe), isFalse);
    },
  );

  test(
    '5a anahtarsızken hatırlatıcı eklenirse bellek değişikliği geri alınır',
    () async {
      EncryptedBoxOpener.debugCipherProvider = null;
      await HiveService.initForTesting(tempDir.path);
      NotificationService.initialize(); // statik belleği depodan kur
      NotificationService.dispose();
      final before = NotificationService.reminders.length;
      NotificationService.addReminder(
        const ScheduledReminder(
          id: 'r-anahtarsiz',
          title: 'T',
          category: 'custom',
          hour: 9,
          minute: 0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(NotificationService.reminders.length, before);
      expect(
        NotificationService.reminders.any((r) => r.id == 'r-anahtarsiz'),
        isFalse,
      );
    },
  );

  ScheduledReminder rem(String id) => ScheduledReminder(
    id: id,
    title: 'T$id',
    category: 'custom',
    hour: 9,
    minute: 0,
  );

  // Belleği depodaki kalıcı durumdan yeniden kurar (statik durumu sıfırlar).
  void resyncFromStore() {
    NotificationService.initialize();
    NotificationService.dispose();
  }

  test(
    '5b anahtarsızken eşzamanlı iki ekleme: bellek kalıcı durumla aynı',
    () async {
      EncryptedBoxOpener.debugCipherProvider = null;
      await HiveService.initForTesting(tempDir.path);
      resyncFromStore();
      expect(NotificationService.reminders, isEmpty);
      NotificationService.addReminder(rem('a'));
      NotificationService.addReminder(rem('b'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(NotificationService.reminders.map((r) => r.id), isEmpty);
    },
  );

  test(
    '5c anahtarsızken silme ve açma-kapama başarısızsa kalıcı durum döner',
    () async {
      EncryptedBoxOpener.debugCipherProvider = null;
      await HiveService.initForTesting(tempDir.path);
      await HiveService.writeAppMeta({
        'reminders': [rem('k1').toMap()],
      });
      await HiveService.initForTesting(
        tempDir.path,
      ); // diskten (dynamic harita)
      resyncFromStore();
      expect(NotificationService.reminders.map((r) => r.id), ['k1']);
      NotificationService.toggleReminder('k1', false);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(NotificationService.reminders.single.enabled, isTrue);
      NotificationService.removeReminder('k1');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(NotificationService.reminders.map((r) => r.id), ['k1']);
    },
  );

  test('5d geçici hatayla başarısız A, ardından başarılı B: B kalıcı ve '
      'bellekte; zincir çalışmaya devam eder', () async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await HiveService.initForTesting(tempDir.path);
    resyncFromStore();
    expect(NotificationService.reminders, isEmpty);
    var calls = 0;
    List<Object?>? persisted;
    NotificationService.debugWriter = (data) async {
      if (++calls == 1) throw StateError('geçici hata');
      persisted = data['reminders'] as List<Object?>;
    };
    NotificationService.addReminder(rem('a')); // başarısız olacak
    NotificationService.addReminder(rem('b')); // sırada bekliyor
    await NotificationService.settled;
    expect(NotificationService.reminders.map((r) => r.id), ['b']);
    expect(persisted!.map((e) => (e as Map)['id']), ['b']);
    NotificationService.addReminder(rem('c')); // zincir hâlâ canlı
    await NotificationService.settled;
    expect(NotificationService.reminders.map((r) => r.id), ['b', 'c']);
    expect(persisted!.map((e) => (e as Map)['id']), ['b', 'c']);
  });

  test('5e bozuk hatırlatıcı öğesi atlanır, açılış çökmez', () async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await HiveService.initForTesting(tempDir.path);
    await HiveService.writeAppMeta({
      'reminders': [
        rem('ok').toMap(),
        {'id': 1},
        'x',
        {'id': 'z', 'title': 't', 'hour': 'bozuk', 'minute': 0},
      ],
    });
    await HiveService.initForTesting(tempDir.path);
    expect(resyncFromStore, returnsNormally);
    expect(NotificationService.reminders.map((r) => r.id), ['ok']);
    await HiveService.writeAppMeta({'reminders': 5});
    expect(resyncFromStore, returnsNormally);
    expect(NotificationService.reminders, isEmpty);
  });

  test('6 kutuda anahtar varken bayat eski kopya değil yeni döner', () async {
    await boot();
    await PersonalMetaBox.write({'okrCycles': personal['okrCycles']});
    await HiveService.writeAppMeta({
      'okrCycles': {'x': 'BAYAT'},
    });
    expect(
      jsonEncode(PersonalMetaBox.read()['okrCycles']),
      jsonEncode(personal['okrCycles']),
    );
  });

  test('7 hesap silmede yeni kutu dosyası ve baytlar gider', () async {
    await boot();
    await PersonalMetaBox.write(personal);
    await HiveService.clearAllUserData();
    // L2-102: silinen dosyanın yerine boş kutu açılır (öteki kutular gibi);
    // içinde tek bayt yoktur.
    final fresh = File('${tempDir.path}/${PersonalMetaBox.boxName}.hive');
    expect(fresh.lengthSync(), 0);
    expect(Hive.box<dynamic>(PersonalMetaBox.boxName).keys, isEmpty);
    expect(PersonalMetaBox.read(), isEmpty);
    expect(rawContains(PersonalMetaBox.boxName, probe), isFalse);
  });
}
