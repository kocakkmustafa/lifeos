// LIFE-118c: sorulmuş soru defteri kalıcıdır (kutu yeniden açılınca kalır) ve
// "yanlış · gizle" anahtarlarıyla karışmaz.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/features/brain/data/hidden_insights_store.dart';

import '../../helpers/test_box_cipher.dart';

void main() {
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('smart_question_store_test');
    Hive.init(dir.path);
    useTestBoxCipher();
  });
  tearDown(() async {
    clearTestBoxCipher();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('kayıt kutu yeniden açılınca da durur, an UTC korunur', () async {
    final at = DateTime.utc(2026, 12, 16, 9, 30);
    await persistSmartQuestionAsked(
      'guest',
      AskedQuestion('routine_a|b', SmartQuestionKind.gap, at),
    );
    await Hive.close();
    Hive.init(dir.path);
    final got = await loadSmartQuestionAsked('guest');
    expect(got, hasLength(1));
    expect(got.single.metricKey, 'routine_a|b');
    expect(got.single.kind, SmartQuestionKind.gap);
    expect(got.single.askedAt.toUtc(), at);
  });

  test('aynı ölçüm+tür tek kayıt (son an kazanır)', () async {
    await persistSmartQuestionAsked(
      'guest',
      AskedQuestion(
        'water',
        SmartQuestionKind.shift,
        DateTime.utc(2026, 12, 1),
      ),
    );
    await persistSmartQuestionAsked(
      'guest',
      AskedQuestion(
        'water',
        SmartQuestionKind.shift,
        DateTime.utc(2026, 12, 9),
      ),
    );
    final got = await loadSmartQuestionAsked('guest');
    expect(got, hasLength(1));
    expect(got.single.askedAt.toUtc(), DateTime.utc(2026, 12, 9));
  });

  test('gizlenen örüntü anahtarlarıyla karışmaz', () async {
    await persistHiddenInsightKey('sleep__mood');
    await persistSmartQuestionAsked(
      'guest',
      AskedQuestion('water', SmartQuestionKind.gap, DateTime.utc(2026, 12, 9)),
    );
    expect(await loadHiddenInsightKeys(), {'sleep__mood'});
    expect((await loadSmartQuestionAsked('guest')).single.metricKey, 'water');
  });

  test('defter hesap başına ayrıdır', () async {
    final at = DateTime.utc(2026, 12, 9);
    await persistSmartQuestionAsked(
      'acc-a',
      AskedQuestion('water', SmartQuestionKind.gap, at),
    );
    expect(await loadSmartQuestionAsked('acc-a'), hasLength(1));
    expect(await loadSmartQuestionAsked('acc-b'), isEmpty);
    expect(await loadSmartQuestionAsked('guest'), isEmpty);
  });

  test('taze kurulumda boş, hata atmaz', () async {
    expect(await loadSmartQuestionAsked('guest'), isEmpty);
  });
}
