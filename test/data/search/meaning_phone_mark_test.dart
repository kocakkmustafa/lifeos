// L2-190: the random mark of this phone the meaning consent names.
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// ignore: depend_on_referenced_packages, a store that does not answer stands in for the one of the phone
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/search/meaning_phone_mark.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storage = FlutterSecureStorage();

  setUp(() {
    MeaningPhoneMark.debugReset();
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('reading makes no mark', () async {
    expect(MeaningPhoneMark.current(), isNull);
    await MeaningPhoneMark.load();
    expect(MeaningPhoneMark.current(), isNull);
    expect(await storage.readAll(), isEmpty);
  });

  test('made once, kept over a new start, another one on another '
      'phone', () async {
    final mark = await MeaningPhoneMark.ensure();
    expect(mark, isNotEmpty);
    expect(MeaningPhoneMark.current(), mark);
    expect(await MeaningPhoneMark.ensure(), mark);

    MeaningPhoneMark.debugReset();
    expect(MeaningPhoneMark.current(), isNull, reason: 'not read yet');
    await MeaningPhoneMark.load();
    expect(MeaningPhoneMark.current(), mark);

    MeaningPhoneMark.debugReset();
    FlutterSecureStorage.setMockInitialValues({});
    expect(await MeaningPhoneMark.ensure(), isNot(mark));
  });

  test('listeners are told when the mark was read', () async {
    FlutterSecureStorage.setMockInitialValues({
      MeaningPhoneMark.storageKey: 'phone-1',
    });
    var told = 0;
    void count() => told++;
    MeaningPhoneMark.changes.addListener(count);
    addTearDown(() => MeaningPhoneMark.changes.removeListener(count));
    expect(MeaningPhoneMark.current(), isNull);
    await MeaningPhoneMark.load();
    expect(told, 1);
    expect(MeaningPhoneMark.current(), 'phone-1');
  });

  test('erased meanwhile: a new one is made', () async {
    final mark = await MeaningPhoneMark.ensure();
    await storage.deleteAll();
    expect(await MeaningPhoneMark.ensure(), isNot(mark));
  });

  test('a store that does not answer: no mark, tried again later', () async {
    FlutterSecureStoragePlatform.instance = _Locked();
    await MeaningPhoneMark.load();
    expect(MeaningPhoneMark.current(), isNull);
    await expectLater(
      MeaningPhoneMark.ensure(),
      throwsA(isA<PlatformException>()),
    );
    await MeaningPhoneMark.load();
    FlutterSecureStorage.setMockInitialValues({
      MeaningPhoneMark.storageKey: 'phone-1',
    });
    expect(MeaningPhoneMark.current(), isNull);
    await MeaningPhoneMark.load();
    expect(MeaningPhoneMark.current(), 'phone-1');
  });
}

class _Locked extends FlutterSecureStoragePlatform {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw PlatformException(code: 'locked');
}
