import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/set_aside_retirement.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';

// L2-021 · yana alınan klasör, geri yükleme kanıtlanmadan ASLA silinmez.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late Directory documents;
  late Directory support;
  final restoredAt = DateTime.utc(2026, 12, 1, 9);
  final due = restoredAt.add(SetAsideFolders.keepAfterRestore);
  const first = 'lifeos_yana_2026-12-01';
  const second = 'lifeos_yana_2026-12-01_2';

  Directory folder(Directory parent, String name, {DateTime? completedAt}) {
    final dir = Directory('${parent.path}/$name')..createSync();
    File('${dir.path}/app_meta.hive').writeAsStringSync('x');
    if (completedAt != null) SetAsideFolders.markCompleted([dir], completedAt);
    return dir;
  }

  Future<int> remove({DateTime? now, Future<bool> Function()? opened}) =>
      SetAsideFolders.removeProven(
        documentsDir: documents,
        supportDir: support,
        restoredDataOpened: opened ?? () async => true,
        now: now ?? due,
      );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      '${first}_lifeos_db_key_v1': 'synthetic-old',
      'lifeos_db_key_v1': 'synthetic-live',
    });
    root = Directory.systemTemp.createTempSync('lifeos_set_aside_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
  });
  tearDown(() => root.deleteSync(recursive: true));

  Future<Set<String>> keys() async =>
      (await const FlutterSecureStorage().readAll()).keys.toSet();

  test('üç koşul sağlanınca iki kökteki klasör ve yedek anahtar silinir, '
      'canlı anahtar kalır', () async {
    final a = folder(documents, first, completedAt: restoredAt);
    final b = folder(support, first, completedAt: restoredAt);
    final live = File('${support.path}/app_meta.hive')..writeAsStringSync('y');

    expect(await remove(), 2);

    expect(a.existsSync() || b.existsSync(), isFalse);
    expect(live.existsSync(), isTrue);
    expect(await keys(), {'lifeos_db_key_v1'});
  });

  final kept = <String, Future<int> Function()>{
    'süre dolmadı': () => remove(now: due.subtract(const Duration(seconds: 1))),
    'saat geri alınmış': () => remove(now: DateTime.utc(2020)),
    'veriler açılamadı': () => remove(opened: () async => false),
    'açılış denetimi hata verdi': () =>
        remove(opened: () async => throw StateError('kapalı')),
    'geri yükleme sürüyor': () {
      File(
        '${support.path}/${SetAsideFolders.restoreMarkerName}',
      ).writeAsStringSync('{}');
      return remove();
    },
  };
  for (final c in kept.entries) {
    test('${c.key}: hiçbir şey silinmez', () async {
      final dir = folder(support, first, completedAt: restoredAt);
      expect(await c.value(), 0);
      expect(File('${dir.path}/app_meta.hive').existsSync(), isTrue);
      expect(await keys(), contains('${first}_lifeos_db_key_v1'));
    });
  }

  test('bitiş kaydı olmayan ya da bozuk klasör kalır; anahtarlar da', () async {
    final proven = folder(support, first, completedAt: restoredAt);
    final abandoned = folder(support, second);
    final broken = folder(documents, second);
    File(
      '${broken.path}/${SetAsideFolders.completedName}',
    ).writeAsStringSync('{');

    expect(await remove(now: DateTime.utc(2030)), 1);

    expect(proven.existsSync(), isFalse);
    expect(abandoned.existsSync(), isTrue);
    expect(broken.existsSync(), isTrue);
    expect(await keys(), contains('${first}_lifeos_db_key_v1'));
  });

  test('yarıda kesilen silme sonraki açılışta tamamlanır', () async {
    final dir = folder(support, first, completedAt: restoredAt);
    File('${dir.path}/app_meta.hive').deleteSync(); // kesinti: kayıt duruyor
    expect(await remove(), 1);
    expect(dir.existsSync(), isFalse);
  });

  test('beyin deposu kalıcı açılmadıysa veri "açıldı" sayılmaz', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await restoredDataReadable(container), isFalse);
  });
}
