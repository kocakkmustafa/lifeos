// LIFE-UI-09a: bekleyen sohbet notu hesap kapsamlıdır ve cihaz silmede gider.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('chat-pending-scope-');
    await HiveService.initForTesting(
      directory.path,
      cipher: HiveAesCipher(List.generate(32, (i) => i)),
    );
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  final note = ChatPendingNote(
    id: '1',
    text: 'gizli not',
    createdAt: DateTime.utc(2026, 11, 18),
  );

  test('başka hesap ya da misafir bekleyen notu görmez', () async {
    var scope = 'user-a';
    final store = ChatPendingStore(scope: () => scope);
    expect(await store.save([note]), isTrue);
    expect(store.load().single.text, 'gizli not');
    scope = 'user-b';
    expect(store.load(), isEmpty);
    scope = 'guest';
    expect(store.load(), isEmpty);
    scope = 'user-a';
    expect(store.load(), hasLength(1));
  });

  test('tam cihaz silme bekleyen notu temizler', () async {
    final store = ChatPendingStore(scope: () => 'user-a');
    expect(await store.save([note]), isTrue);
    expect(HiveService.readSecureSetting(store.key), isNotNull);
    await HiveService.clearAllUserData();
    expect(HiveService.readSecureSetting(store.key), isNull);
    expect(store.load(), isEmpty);
  });
}
