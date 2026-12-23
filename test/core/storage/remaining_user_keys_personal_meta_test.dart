// YENİ-10 dilim 7b: düz `app_meta`da kalan kullanıcı sınıfı anahtarlar
// (su hedefi/hatırlatma, sağlık eşitleme zamanı, inceleme istemi sayaçları,
// yerel yapay zekâ rızası, geliştirici kancası) şifreli kutuya göçer.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:in_app_review/in_app_review.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/notification_service.dart';
import 'package:lifeos/core/services/review_prompt_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 7 + 3) % 256);
  const probe = '2023-01-01T00:00:00.000_PROBE_YENI10H';
  const moved = <String, Object?>{
    'hydrationGoalMl': 3333,
    'hydrationReminderMin': 45,
    'lastHealthSyncTime': probe,
    'reviewActiveDays': ['2026-01-01'],
    'reviewLastPromptAt': '2026-01-02T00:00:00.000',
    'reviewPromptCount': 2,
    'gemmaDownloadConsentV1': true,
    'debugPremiumOverride': true,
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

  bool metaHasMoved() {
    final meta = HiveService.readAppMeta() ?? const {};
    return moved.keys.any(meta.containsKey);
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10h_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('0 kutu anahtar kümesi taşınan sekiz anahtarı içerir', () {
    expect(PersonalMetaBox.keys.containsAll(moved.keys), isTrue);
  });

  test('1 yazıcılar şifreli kutuya yazar, düz app_meta\'da iz yok', () async {
    await boot();
    await HiveService.writeHydrationGoalMl(3333);
    await HiveService.writeDebugPremiumOverride(true);
    await NotificationService.setHydrationInterval(45);
    await ReviewPromptService().recordPositiveMoment();
    expect(metaHasMoved(), isFalse);
    expect(HiveService.readHydrationGoalMl(), 3333);
    expect(HiveService.readDebugPremiumOverride(), isTrue);
    expect(NotificationService.hydrationInterval, 45);
    final box = Hive.box<dynamic>(PersonalMetaBox.boxName);
    expect(box.get('guest::hydrationGoalMl'), 3333);
    expect((box.get('reviewActiveDays') as List).length, 1);
  });

  test(
    '2 eski düz kopya göçle şifreliye geçer, doğrulanınca düz silinir',
    () async {
      await boot();
      await HiveService.writeAppMeta({...moved, 'reduceMotion': true});
      expect(rawContains('app_meta', probe), isTrue, reason: 'ön koşul');
      await boot(); // yeniden başlatma → göç
      expect(metaHasMoved(), isFalse);
      expect(HiveService.readAppMeta()!['reduceMotion'], true);
      final read = PersonalMetaBox.read();
      for (final e in moved.entries) {
        expect(jsonEncode(read[e.key]), jsonEncode(e.value), reason: e.key);
      }
      expect(HiveService.readHydrationGoalMl(), 3333);
      await Hive.close();
      expect(rawContains('app_meta', probe), isFalse);
      expect(rawContains(PersonalMetaBox.boxName, probe), isFalse);
    },
  );

  test('3 eşitlik doğrulanamazsa eski düz kopya silinmez', () async {
    await boot();
    await HiveService.writeAppMeta({...moved});
    await PersonalMetaBox.migrateLegacy(
      readMeta: HiveService.readAppMeta,
      writeMeta: HiveService.writeAppMeta,
      compactMeta: () async {},
      readBack: (_) => null,
    );
    expect(
      (HiveService.readAppMeta() ?? const {}).keys.toSet().containsAll(
        moved.keys,
      ),
      isTrue,
    );
  });

  test(
    '6 inceleme istemi beklerken yapılan başka kişisel yazım ezilmez',
    () async {
      await boot();
      await HiveService.writeHydrationGoalMl(3000);
      final gate = Completer<bool>();
      final review = _GatedReview(gate.future);
      final pending = ReviewPromptService(
        review: review,
      ).recordPositiveMoment(milestone: true);
      // İstem sistemden yanıt beklerken başka bir akış su hedefini yazar.
      await HiveService.writeHydrationGoalMl(4444);
      gate.complete(true);
      await pending;
      expect(review.requested, 1);
      expect(HiveService.readHydrationGoalMl(), 4444);
      final read = PersonalMetaBox.read();
      expect(read['hydrationGoalMl'], 4444);
      expect(read['reviewPromptCount'], 1);
    },
  );

  group('veri anahtarı yokken', () {
    setUp(() async {
      EncryptedBoxOpener.debugCipherProvider = null;
      await HiveService.initForTesting(tempDir.path);
    });

    test('4 yazıcılar StateError fırlatır, düze yazılmaz', () async {
      await expectLater(HiveService.writeHydrationGoalMl(1), throwsStateError);
      await expectLater(
        HiveService.writeDebugPremiumOverride(true),
        throwsStateError,
      );
      await expectLater(
        NotificationService.setHydrationInterval(5),
        throwsStateError,
      );
      expect(metaHasMoved(), isFalse);
      expect(HiveService.readHydrationGoalMl(), 2500); // varsayılan
      expect(
        File('${tempDir.path}/${PersonalMetaBox.boxName}.hive').existsSync(),
        isFalse,
      );
    });

    test('5 inceleme istemi anahtarsızken sessizce yazmaz', () async {
      await ReviewPromptService().recordPositiveMoment();
      expect(metaHasMoved(), isFalse);
    });
  });
}

/// `isAvailable` testin açtığı kapı tamamlanana dek bekler.
class _GatedReview extends Fake implements InAppReview {
  _GatedReview(this._gate);
  final Future<bool> _gate;
  int requested = 0;

  @override
  Future<bool> isAvailable() => _gate;

  @override
  Future<void> requestReview() async => requested++;
}
