import 'package:lifeos/core/storage/capture_erase_intents.dart';

/// Bellekte kalıcı niyet; [locked]: niyet yazılamıyor (silme başlayamaz).
class MemoryEraseIntents extends CaptureEraseIntents {
  final rows = <String, CaptureEraseIntent>{};
  bool locked = false;
  @override
  Future<String> begin(String scope, CaptureEraseIntent intent) async {
    if (locked) throw StateError('kilitli');
    final key = '$scope::${rows.length}';
    rows[key] = intent;
    return key;
  }

  @override
  Future<void> advance(String key, int step) async {}
  @override
  Future<void> clear(String key) async => rows.remove(key);
  @override
  Future<List<String>> pending(String scope) async => [
    for (final k in rows.keys)
      if (k.startsWith('$scope::')) k,
  ];
  @override
  Future<CaptureEraseIntent?> read(String key) async => rows[key];
}
