// YENİ-10 dilim 2: kişisel Hive kutuları şifreli deftere göçer.
// Kanıt ham disk baytlarıyla ve anahtarsız açma denemesiyle verilir.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_boxes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 7 + 9) % 256);
  final boxes = [...PersonalBoxes.names, PersonalBoxes.legacyDaily];

  String probe(String box) => 'PROBE_${box.toUpperCase()}_YENI10B';

  // 1.6.1 biçimli düz veri: Box<Map>, iç içe Map/List, benzersiz dizgiler.
  Map<String, Map<dynamic, dynamic>> sample(String box) => {
    'guest::a': {
      'id': 'a',
      'title': probe(box),
      'tags': ['t1', '${probe(box)}_TAG'],
      'nested': {'n': 1, 'f': 2.5, 'ok': true, 'when': '2026-01-02'},
    },
    'guest::b': {
      'id': 'b',
      'note': '${probe(box)}_B',
      'list': <int>[1, 2, 3],
    },
  };

  Future<void> seedPlain(Iterable<String> names) async {
    Hive.init(tempDir.path);
    for (final name in names) {
      final box = await Hive.openBox<Map>(name);
      await box.putAll(sample(name));
      await box.flush();
      await box.close();
    }
    await Hive.close();
  }

  Future<void> boot({bool withKey = true}) => HiveService.initForTesting(
    tempDir.path,
    cipher: withKey ? HiveAesCipher(testKey) : null,
  );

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

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10b_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    EncryptedBoxOpener.debugAfterStagingClosed = null;
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test(
    '1 göç sonrası her .hive anahtarsız açılamaz, ham baytta değer yok',
    () async {
      await seedPlain(boxes);
      for (final b in boxes) {
        expect(rawContains(b, probe(b)), isTrue, reason: 'ön koşul $b');
      }
      await boot();
      await Hive.close();
      for (final b in boxes) {
        expect(File('${tempDir.path}/$b.hive').existsSync(), isTrue, reason: b);
        expect(rawContains(b, probe(b)), isFalse, reason: 'ham bayt $b');
        expect(rawContains(b, '${probe(b)}_TAG'), isFalse, reason: b);
        // Anahtarsız açma: kopya üzerinde, kurtarma kapalı → 0 başarı.
        final copyDir = await Directory.systemTemp.createTemp('lifeos_y10b_c_');
        try {
          File('${tempDir.path}/$b.hive').copySync('${copyDir.path}/$b.hive');
          Hive.init(copyDir.path);
          Object? opened;
          try {
            final box = await Hive.openBox<Map>(b, crashRecovery: false);
            opened = box.length;
            await box.close();
          } catch (_) {
            opened = null;
          }
          expect(opened, isNull, reason: 'anahtarsız açıldı: $b');
        } finally {
          await Hive.close();
          await copyDir.delete(recursive: true);
        }
      }
      expect(
        Directory(
          tempDir.path,
        ).listSync().where((e) => e.path.contains('__enc')),
        isEmpty,
        reason: 'hazırlık kalıntısı',
      );
    },
  );

  test('2 1.6.1 örnek verisiyle göç: kayıt sayısı ve içerik eşit', () async {
    await seedPlain(boxes);
    await boot();
    for (final b in PersonalBoxes.names) {
      final box = Hive.box<Map>(b);
      expect(box.length, 2, reason: b);
      expect(box.toMap(), equals(sample(b)), reason: b);
    }
    final daily = await HiveService.openLegacyDailyBox();
    expect(daily.toMap(), equals(sample(PersonalBoxes.legacyDaily)));
    // Yeniden başlatma: şifreli kutudan aynı içerik.
    await Hive.close();
    await boot();
    for (final b in PersonalBoxes.names) {
      expect(Hive.box<Map>(b).toMap(), equals(sample(b)), reason: b);
    }
  });

  test(
    '3 yazma sonrası silme öncesi kesinti → yeniden başlatma: kayıp 0',
    () async {
      const name = 'weekly_insights';
      await seedPlain([name]);
      // Kesinti A: hazırlık yazıldı/doğrulama sırasında süreç öldü.
      EncryptedBoxOpener.debugAfterStagingClosed = (_) async =>
          throw StateError('simulated crash');
      Hive.init(tempDir.path);
      await expectLater(PersonalBoxes.open(name), throwsA(isA<StateError>()));
      expect(
        rawContains(name, probe(name)),
        isTrue,
        reason: 'düz kaynak sağlam',
      );
      await Hive.close();
      EncryptedBoxOpener.debugAfterStagingClosed = null;
      Hive.init(tempDir.path);
      var box = await PersonalBoxes.open(name);
      expect(box.toMap(), equals(sample(name)));
      await Hive.close();
      expect(rawContains(name, probe(name)), isFalse);
      expect(File('${tempDir.path}/${name}__enc.hive').existsSync(), isFalse);

      // Kesinti B: hazırlık tamam, defter "promoting", düz kaynak hâlâ yerinde.
      const other = 'streak_user_status';
      await seedPlain([other]);
      final cipher = HiveAesCipher(testKey);
      Hive.init(tempDir.path);
      final stage = await Hive.openBox<Map>(
        '${other}__enc',
        encryptionCipher: cipher,
        crashRecovery: false,
      );
      await stage.putAll(sample(other));
      await stage.close();
      final reg = await Hive.openBox('box_cipher_registry');
      await reg.put(other, 'promoting');
      await reg.flush();
      await Hive.close();
      Hive.init(tempDir.path);
      box = await PersonalBoxes.open(other);
      expect(box.toMap(), equals(sample(other)));
      await Hive.close();
      expect(rawContains(other, probe(other)), isFalse);
      expect(File('${tempDir.path}/${other}__enc.hive').existsSync(), isFalse);
    },
  );

  test('4 doğrulama başarısızsa düz kopya SİLİNMEZ', () async {
    const name = 'lifeos_lifestyle';
    await seedPlain([name]);
    final before = File('${tempDir.path}/$name.hive').readAsBytesSync();
    EncryptedBoxOpener.debugAfterStagingClosed = (n) async {
      // Hazırlık kopyasını bozar: bir kayıt silinir.
      final stage = await Hive.openBox<Map>(
        '${n}__enc',
        encryptionCipher: HiveAesCipher(testKey),
        crashRecovery: false,
      );
      await stage.delete('guest::b');
      await stage.close();
    };
    Hive.init(tempDir.path);
    await expectLater(PersonalBoxes.open(name), throwsA(isA<StateError>()));
    await Hive.close();
    expect(File('${tempDir.path}/$name.hive').readAsBytesSync(), before);
    Hive.init(tempDir.path);
    final reg = await Hive.openBox('box_cipher_registry');
    expect(reg.get(name), isNot(true), reason: 'şifreli diye işlenmemeli');
    await reg.close();
    // Bozulma giderilince göç tamamlanır, kayıp yok.
    EncryptedBoxOpener.debugAfterStagingClosed = null;
    final box = await PersonalBoxes.open(name);
    expect(box.toMap(), equals(sample(name)));
  });

  test('5 anahtar yokken hiçbir şey yazılmaz/silinmez', () async {
    EncryptedBoxOpener.debugCipherProvider = () async => null;
    await seedPlain(boxes);
    final before = {
      for (final b in boxes)
        b: File('${tempDir.path}/$b.hive').readAsBytesSync(),
    };
    await boot(withKey: false);
    for (final b in PersonalBoxes.names) {
      expect(Hive.box<Map>(b).toMap(), equals(sample(b)), reason: b);
    }
    await Hive.close();
    for (final b in boxes) {
      expect(File('${tempDir.path}/$b.hive').readAsBytesSync(), before[b]);
      expect(File('${tempDir.path}/${b}__enc.hive').existsSync(), isFalse);
    }
    Hive.init(tempDir.path);
    expect(
      await EncryptedBoxOpener.registeredBoxNames(),
      isNot(anyOf(boxes.map(contains))),
    );
  });

  test('6 hesap silmede yeni şifreli kutular temizlenir', () async {
    await seedPlain(boxes);
    await boot();
    ScopeService.setCurrentUserId('scope-a');
    await HiveService.writeTracker('t-a', {
      'id': 't-a',
      'title': 'PROBE_SCOPE_A',
    });
    await Hive.box<Map>(
      'streak_day_statuses',
    ).put('2026-01-01', {'p': 'PROBE_STREAK'});
    await Hive.box<Map>('onboarding_flags').put('flag', {'p': 'PROBE_ONB'});
    // Kapsamlı silme: yalnız o kapsamın satırı gider.
    expect(await HiveService.clearScopeData('scope-a'), greaterThan(0));
    expect(HiveService.readTrackers(), isEmpty);
    // Tam silme: kalan her yeni kutu boşalır, dosyalarda iz kalmaz.
    ScopeService.setCurrentUserId(null);
    await HiveService.clearAllUserData();
    for (final b in PersonalBoxes.names) {
      expect(Hive.box<Map>(b).isEmpty, isTrue, reason: b);
    }
    await Hive.close();
    for (final b in boxes) {
      expect(rawContains(b, probe(b)), isFalse, reason: b);
    }
    expect(rawContains('streak_day_statuses', 'PROBE_STREAK'), isFalse);
    expect(
      File('${tempDir.path}/${PersonalBoxes.legacyDaily}.hive').existsSync(),
      isFalse,
      reason: 'lifeos_daily diskten silinmeli',
    );
  });

  test(
    '4b aynı sayıda kayıtla DEĞER değişirse doğrulama düşer, düz kopya kalır',
    () async {
      const name = 'weekly_insights';
      await seedPlain([name]);
      final before = File('${tempDir.path}/$name.hive').readAsBytesSync();
      EncryptedBoxOpener.debugAfterStagingClosed = (n) async {
        final stage = await Hive.openBox<Map>(
          '${n}__enc',
          encryptionCipher: HiveAesCipher(testKey),
          crashRecovery: false,
        );
        await stage.put('guest::b', {
          'id': 'b',
          'note': 'DEGISTI',
          'list': [9],
        });
        await stage.close();
      };
      Hive.init(tempDir.path);
      await expectLater(PersonalBoxes.open(name), throwsA(isA<StateError>()));
      await Hive.close();
      expect(File('${tempDir.path}/$name.hive').readAsBytesSync(), before);
      EncryptedBoxOpener.debugAfterStagingClosed = null;
      final box = await PersonalBoxes.open(name);
      expect(box.toMap(), equals(sample(name)));
    },
  );

  test('7 deepEq: NaN ve == tanımsız nesne eşit; farklı ilkel eşit değil', () {
    final eq = EncryptedBoxOpener.deepEqForTest;
    expect(
      eq(
        {
          'x': double.nan,
          'l': [1, double.nan],
        },
        {
          'x': double.nan,
          'l': [1, double.nan],
        },
      ),
      isTrue,
    );
    expect(eq({'o': _Plain(1)}, {'o': _Plain(1)}), isTrue);
    expect(eq(_Plain(1), _Plain(2)), isFalse);
    expect(eq({'a': 1}, {'a': 2}), isFalse);
    expect(eq('1', 1), isFalse);
    expect(eq(1, 1.5), isFalse);
    expect(eq(null, _Plain(1)), isFalse);
  });
}

/// `==` tanımlamaz (TypeAdapter nesnelerini taklit eder).
class _Plain {
  _Plain(this.v);
  final int v;
  @override
  String toString() => 'Plain($v)';
}
