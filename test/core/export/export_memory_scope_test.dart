// YENI-80a: memory facts are exported per account only.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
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

  test('export holds only the exporting scope facts, tombstones too', () async {
    final box = await Hive.openBox<dynamic>('ai_memory_facts');
    MemoryFact f(String id, String c, {bool deleted = false}) => MemoryFact(
      id: id,
      content: c,
      addedAt: '2026-12-01T00:00:00Z',
      deleted: deleted,
      deletedAt: deleted ? '2026-12-02T00:00:00Z' : null,
    );
    await box.put('acct-a::1', f('1', 'a-secret-live').toMap());
    await box.put('acct-a::2', f('2', 'a-secret-tomb', deleted: true).toMap());
    await box.put('acct-b::3', f('3', 'b-own-fact').toMap());
    await box.put('legacy-4', f('legacy-4', 'legacy-hidden').toMap());
    ScopeService.setCurrentUserId('acct-b');
    addTearDown(() => ScopeService.setCurrentUserId(null));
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
    expect(json, contains('b-own-fact'));
    expect(json, isNot(contains('a-secret')));
    expect(json, isNot(contains('legacy-hidden')));
  });
}
