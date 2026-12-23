// LIFE-UI-08d — PSS-10 kalıcı depo (gerçek Hive, SQLCipher'sız şifreli kutu) ve
// DEL-02: kayıt hesap silme kapsamında; silme sonrası kayıt yok.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/data/repositories/pss10_repository.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

PSS10Result _r(String id, DateTime date, List<int> responses) => PSS10Result(
  id: id,
  date: date,
  responses: responses,
  totalScore: PSS10Result.computeTotal(responses),
);

void main() {
  late Directory support;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 11 + 3) % 256));

  setUp(() async {
    support = await Directory.systemTemp.createTemp('lifeos_08d_pss_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(support.path, cipher: cipher);
  });
  tearDown(() async {
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await support.delete(recursive: true);
  });

  test('kutu boşken sonuç yok (uydurma yok)', () async {
    expect(await Pss10Repository().getAll(), isEmpty);
    expect(await Pss10Repository().latest(), isNull);
  });

  test('yaz → yeni depo örneği/sağlayıcı kapsamı aynı kaydı okur', () async {
    final a = _r('a', DateTime(2026, 11, 1, 9), [1, 2, 3, 0, 1, 2, 3, 4, 0, 1]);
    final b = _r('b', DateTime(2026, 11, 18, 21), List.filled(10, 2));
    await Pss10Repository().save(b);
    await Pss10Repository().save(a);
    // Aynı id çift kayıt üretmez.
    await Pss10Repository().save(a);

    final all = await Pss10Repository().getAll();
    expect(all.map((e) => e.id), ['a', 'b'], reason: 'tarihe göre artan');
    expect(all.first.responses, [1, 2, 3, 0, 1, 2, 3, 4, 0, 1]);
    expect(all.first.totalScore, 17);
    expect(all.last.totalScore, 20);
    expect(all.every((e) => e.totalScore >= 0 && e.totalScore <= 40), isTrue);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final latest = (await container.read(pss10ResultsProvider.future)).last;
    expect(latest.id, 'b');
    expect(container.read(latestPSS10Provider)!.id, 'b');
  });

  test('bozuk kayıt atlanır; geçerli olan okunur', () async {
    await Hive.box<Map>('health_v2_cache').put(
      'guest::${Pss10Repository.storageKey}',
      {
        'list': [
          {'id': 'bad'},
          _r('ok', DateTime(2026, 11, 2), List.filled(10, 1)).toJson(),
          _r('short', DateTime(2026, 11, 3), [1, 2]).toJson(),
        ],
      },
    );
    final all = await Pss10Repository().getAll();
    expect(all.map((e) => e.id), ['ok']);
  });

  test('save: Map olmayan öğeyi atlar, geçerli kayıtları korur', () async {
    await Hive.box<Map>('health_v2_cache').put(
      'guest::${Pss10Repository.storageKey}',
      {
        'list': [
          'garbage',
          42,
          _r('keep', DateTime(2026, 11, 2), List.filled(10, 1)).toJson(),
        ],
      },
    );
    await Pss10Repository().save(
      _r('new', DateTime(2026, 11, 3), List.filled(10, 2)),
    );
    final all = await Pss10Repository().getAll();
    expect(all.map((e) => e.id), ['keep', 'new']);
  });

  test(
    'DEL-02: PSS-10 kaydı hesap silme kapsamında; silme sonrası yok',
    () async {
      await Pss10Repository().save(
        _r('w1', DateTime(2026, 11, 18), List.filled(10, 3)),
      );
      expect(await Pss10Repository().getAll(), hasLength(1));
      await Hive.box<Map>('health_v2_cache').flush();
      String names() => support
          .listSync()
          .map((f) => f.uri.pathSegments.last)
          .where((n) => n.contains('health_v2_cache'))
          .join(',');
      expect(names(), contains('health_v2_cache'));

      await HiveService.wipeAllDeviceBoxes(supportDir: support);

      expect(
        names(),
        isEmpty,
        reason: 'PSS-10 kaydının bulunduğu kutu silindi',
      );
      // Silme sonrası kutu yeniden açıldığında kayıt yok.
      await Hive.close();
      await HiveService.initForTesting(support.path, cipher: cipher);
      expect(await Pss10Repository().getAll(), isEmpty);
      expect(await Pss10Repository().latest(), isNull);
    },
  );
}
