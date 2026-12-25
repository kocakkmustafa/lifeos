import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';

Future<void> _appendHealthLogJson(String json) async {
  final decoded = jsonDecode(json);
  if (decoded is! Map) return;
  await HiveService.appendLog(Map<String, dynamic>.from(decoded));
}

final appHealthLogPersistFnProvider = Provider<Future<void> Function(String)>((
  ref,
) {
  return _appendHealthLogJson;
});
