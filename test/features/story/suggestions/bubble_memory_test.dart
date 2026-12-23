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
import 'package:lifeos/features/story/suggestions/bubble_memory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('scopeOfOwnerRef: misafir ve hesap; başka biçim reddedilir', () {
    expect(scopeOfOwnerRef('guest'), 'guest');
    expect(scopeOfOwnerRef('acct:u-1'), 'u-1');
    expect(() => scopeOfOwnerRef(''), throwsArgumentError);
    expect(() => scopeOfOwnerRef('acct:'), throwsArgumentError);
    expect(() => scopeOfOwnerRef('u-1'), throwsArgumentError);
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

    test('kişisel anahtar listelerinde', () {
      expect(PersonalMetaBox.keys, contains(storyBubblesClosedKey));
      expect(PersonalMetaBox.personalKeys, contains(storyBubblesClosedKey));
    });
  });
}
