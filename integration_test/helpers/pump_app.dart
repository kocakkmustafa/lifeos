import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/app.dart';
import 'package:lifeos/core/storage/hive_service.dart';

Directory? _tempDir;

Future<void> pumpApp(WidgetTester tester) async {
  _tempDir ??= await Directory.systemTemp.createTemp('lifeos_e2e_');
  await HiveService.initForTesting(_tempDir!.path);
  await tester.pumpWidget(const ProviderScope(child: LifeOSApp()));
  await tester.pumpAndSettle();
}

Future<void> disposeApp() async {
  if (_tempDir != null) {
    await _tempDir!.delete(recursive: true);
    _tempDir = null;
  }
}
