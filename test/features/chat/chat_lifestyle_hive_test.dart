// LIFE-UI-10 — sohbet deposunun GERÇEK Hive yolu: LifestyleWriter'a yazar,
// ekranın okuduğu `lifestyleActivitiesProvider` aynı kaydı döndürür; silme tüm
// satırı götürür.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/chat/chat_life_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('lifestyle_hive_');
    await HiveService.initForTesting(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });

  test('yaz → ekran sağlayıcısı okur → sil → kalmaz', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    const store = HiveChatLifestyleStore();
    expect(c.read(lifestyleActivitiesProvider), isEmpty);

    final a = LifestyleActivity.create(
      category: ActivityCategory.watch,
      title: 'Inception',
      status: ActivityStatus.completed,
    );
    await store.add(a);
    c.invalidate(lifestyleActivitiesProvider);
    final shown = c.read(lifestyleActivitiesProvider);
    expect(shown.map((e) => e.title), ['Inception']);
    expect(shown.single.category, ActivityCategory.watch);
    expect(shown.single.status, ActivityStatus.completed);
    expect(store.all().single.id, a.id);

    await store.delete(a.id);
    c.invalidate(lifestyleActivitiesProvider);
    expect(c.read(lifestyleActivitiesProvider), isEmpty);
    expect(store.all(), isEmpty);
  });
}
