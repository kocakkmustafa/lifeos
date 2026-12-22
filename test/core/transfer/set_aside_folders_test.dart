import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a root that cannot be read keeps the stored list', () async {
    const key = 'lifeos_set_aside_erase_pending';
    SharedPreferences.setMockInitialValues({
      key: ['earlier'],
    });
    final root = await Directory.systemTemp.createTemp('set_aside_');
    final support = Directory('${root.path}/support')..createSync();
    final documents = Directory('${root.path}/documents')..createSync();
    Process.runSync('chmod', ['000', support.path]);
    addTearDown(() {
      Process.runSync('chmod', ['700', support.path]);
      root.deleteSync(recursive: true);
    });
    final prefs = await SharedPreferences.getInstance();

    await SetAsideFolders.eraseAll(
      supportDir: support,
      documentsDir: documents,
    );
    expect(prefs.getStringList(key), ['earlier']);

    Process.runSync('chmod', ['700', support.path]);
    await SetAsideFolders.eraseAll(
      supportDir: support,
      documentsDir: documents,
    );
    expect(prefs.getStringList(key), isNull);
  });
}
