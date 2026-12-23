// L2-066: kapanan balonların sahibe göre hafızası. Kişisel meta kutusunda
// (şifreli) sahibin kapsamında durur; başka hesap kendi balonlarını görür,
// yeniden başlatma hafızayı silmez, iki kez kapatma bir kayıttır.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/suggestions/bubble_memory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('scopeOfOwnerRef: misafir ve hesap; başka biçim reddedilir', () {
    expect(scopeOfOwnerRef('guest'), 'guest');
    expect(scopeOfOwnerRef('acct:u-1'), 'u-1');
    expect(() => scopeOfOwnerRef(''), throwsArgumentError);
    expect(() => scopeOfOwnerRef('acct:'), throwsArgumentError);
    expect(() => scopeOfOwnerRef('u-1'), throwsArgumentError);
    // Yazma kapısının eşlemesinin tam tersi (önek değişirse kırmızı).
    for (final s in ['guest', 'u-1', 'acct-2']) {
      expect(scopeOfOwnerRef(ownerRefForScope(s)), s);
    }
  });

  group('yazma başarısız olunca', () {
    setUp(PersonalMetaBubbleMemory.debugReset);
    tearDown(PersonalMetaBubbleMemory.debugReset);

    test('kapalı kalır ve sonraki kapatmayla yeniden yazılır', () async {
      final stored = <String, dynamic>{};
      var fail = true;
      final m = PersonalMetaBubbleMemory(
        read: ({String? scope}) => {...stored},
        write: (data, {String? scope}) async {
          if (fail) throw StateError('box not ready');
          expect(scope, 'u-a');
          stored.addAll(data);
        },
      );
      await expectLater(m.close('acct:u-a', 'first_story'), throwsStateError);
      expect(stored, isEmpty);
      // Bu süreç boyunca yine kapalı (yeni görünüm de görmez).
      expect(m.closed('acct:u-a'), {'first_story'});
      expect(m.closed('acct:u-b'), isEmpty);

      fail = false;
      await m.close('acct:u-a', 'fill_water');
      expect(stored[storyBubblesClosedKey], ['fill_water', 'first_story']);
      expect(m.closed('acct:u-a'), {'fill_water', 'first_story'});
    });
  });

  test('bellekte: sahip başına, iki kez kapatma bir kez', () async {
    final m = InMemoryBubbleMemory();
    await m.close('guest', 'a');
    await m.close('guest', 'a');
    await m.close('acct:x', 'b');
    expect(m.closed('guest'), {'a'});
    expect(m.closed('acct:x'), {'b'});
    expect(m.closed('acct:y'), isEmpty);
    // Dönen küme bir kopya: dışarıdan değişmez.
    m.closed('guest').add('z');
    expect(m.closed('guest'), {'a'});
  });

  group('kişisel meta kutusunda', () {
    final key = List<int>.generate(32, (i) => (i * 11 + 3) % 256);
    late Directory dir;
    const memory = PersonalMetaBubbleMemory();

    Future<void> boot() =>
        HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));

    setUp(() async {
      PersonalMetaBubbleMemory.debugReset();
      dir = await Directory.systemTemp.createTemp('lifeos_l2_066_');
      EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
      ScopeService.setCurrentUserId(null);
      await boot();
    });

    tearDown(() async {
      ScopeService.setCurrentUserId(null);
      EncryptedBoxOpener.debugCipherProvider = null;
      await Hive.close();
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    test(
      'sahibin kapsamına yazılır, başka sahip görmez, açılışta kalır',
      () async {
        ScopeService.setCurrentUserId('u-a');
        await memory.close('acct:u-a', 'first_story');
        await memory.close('acct:u-a', 'first_story');
        await memory.close('guest', 'fill_water');

        expect(memory.closed('acct:u-a'), {'first_story'});
        expect(memory.closed('guest'), {'fill_water'});
        expect(memory.closed('acct:u-b'), isEmpty);

        final box = Hive.box<dynamic>(PersonalMetaBox.boxName);
        expect(box.get(OwnedBox.key('u-a', storyBubblesClosedKey)), [
          'first_story',
        ]);
        // Düz app_meta'ya hiçbir şey yazılmaz.
        expect(
          HiveService.readAppMeta()?.containsKey(storyBubblesClosedKey) ??
              false,
          isFalse,
        );

        await Hive.close();
        await boot();
        expect(memory.closed('acct:u-a'), {'first_story'});
        expect(memory.closed('guest'), {'fill_water'});
      },
    );

    test('iki hızlı kapatmanın ikisi de kalır (yeniden açılışta da)', () async {
      ScopeService.setCurrentUserId('u-a');
      await Future.wait([
        memory.close('acct:u-a', 'first_story'),
        memory.close('acct:u-a', 'fill_water'),
        memory.close('acct:u-a', 'fill_sleep'),
      ]);
      await Hive.close();
      PersonalMetaBubbleMemory.debugReset();
      await boot();
      expect(memory.closed('acct:u-a'), {
        'first_story',
        'fill_water',
        'fill_sleep',
      });
    });

    test('kişisel anahtar listelerinde', () {
      expect(PersonalMetaBox.keys, contains(storyBubblesClosedKey));
      expect(PersonalMetaBox.personalKeys, contains(storyBubblesClosedKey));
    });
  });
}
