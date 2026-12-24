// L2-083: the people cards of 1.6.1 (one bare key of the device) are exported
// with the owner of the old memory, and only with it. Synthetic data only.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_083_export_');
    await HiveService.initForTesting(dir.path);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<String> exportOf(String user) async {
    ScopeService.setCurrentUserId(user);
    final svc = FullExportService(
      databases: const {},
      appVersion: '9.9.9',
      clock: () => DateTime.utc(2026, 12, 24),
      boxOpener: (name) async =>
          name == 'lifeos' ? Hive.box<dynamic>('lifeos') : null,
    );
    final zip = {
      for (final f in ZipDecoder().decodeBytes(await svc.buildZip()).files)
        if (f.isFile) f.name: utf8.decode(f.content as List<int>),
    };
    return zip['boxes/lifeos.json'] ?? '';
  }

  test('the bare 1.6.1 cards go out with their owner only', () async {
    final main = Hive.box<dynamic>('lifeos');
    await main.put(PeopleCardKeys.legacyKey, ['PEOPLE-BARE']);
    await main.put(PeopleCardKeys.keyOf('acct-b'), ['PEOPLE-B']);
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      GuestDataClaim.memoryLegacyMetaKey: {'owner': 'acct-a'},
    });
    final a = await exportOf('acct-a');
    expect(a, contains('PEOPLE-BARE'));
    expect(a, isNot(contains('PEOPLE-B"')));
    final b = await exportOf('acct-b');
    expect(b, contains('PEOPLE-B'));
    expect(b, isNot(contains('PEOPLE-BARE')));
  });

  test('a card of a take-over cut in the middle is exported once', () async {
    final main = Hive.box<dynamic>('lifeos');
    Map<String, Object?> card(String id) => {
      'id': id,
      'name': 'NAME-$id',
      'isRole': false,
      'createdAt': '2026-10-01T00:00:00.000Z',
      'mentions': <Object>[],
    };
    await main.put(PeopleCardKeys.legacyKey, [card('c1'), card('c2')]);
    await main.put(PeopleCardKeys.keyOf('acct-a'), [card('c1')]);
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      GuestDataClaim.memoryLegacyMetaKey: {'owner': 'acct-a'},
    });
    final a = await exportOf('acct-a');
    expect('NAME-c1'.allMatches(a), hasLength(1));
    expect('NAME-c2'.allMatches(a), hasLength(1));
  });
}
