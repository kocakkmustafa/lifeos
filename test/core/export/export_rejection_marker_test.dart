// YENİ-61c: the content-free "rejected" marker of a derived insight is not
// user data and is left out of the full export; live facts and tombstones
// are exported as before.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_61c_');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('export leaves the rejection marker out', () async {
    final box = await Hive.openBox<dynamic>('ai_memory_facts');
    const live = MemoryFact(
      id: 'live',
      content: 'Prefers morning runs.',
      addedAt: '2026-12-01T00:00:00Z',
    );
    final marker = const MemoryFact(
      id: 'derived-marker',
      content: 'gone',
      addedAt: '2026-10-01T00:00:00Z',
      deleted: true,
      deletedAt: '2026-10-01T00:00:00Z',
      derivedKey: 'marker-key-sleep-mood',
    ).toRejectionMarker();
    // YENI-80a: facts are keyed '<scope>::<id>' (guest scope here).
    await box.put('guest::${live.id}', live.toMap());
    await box.put('guest::${marker.id}', marker.toMap());

    final svc = FullExportService(
      databases: const {},
      appVersion: '9.9.9',
      clock: () => DateTime.utc(2026, 12, 16),
      boxOpener: (name) async => name == 'ai_memory_facts' ? box : null,
    );
    final zip = {
      for (final f in ZipDecoder().decodeBytes(await svc.buildZip()).files)
        if (f.isFile) f.name: utf8.decode(f.content as List<int>),
    };
    final json = zip['boxes/ai_memory_facts.json']!;
    expect(json, contains('Prefers morning runs.'));
    expect(json, isNot(contains('marker-key-sleep-mood')));
    expect(json, isNot(contains('rejectionMarker')));
  });
}
