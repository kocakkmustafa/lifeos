// v2 L9.2 — HomeWidgetService'in sayı-toplama mantığı (done/planned →
// widget özet satırı) ve platform-kanalı hata toleransı.
//
// `home_widget` gerçek bir platform (method channel) paketi; test ortamında
// hiçbir native binding yok. Bu dosya iki şeyi kanıtlar:
//   1) MethodChannel('home_widget') mock'lanınca (fake), servis doğru
//      done/planned değerlerini `saveWidgetData`'ya iletir.
//   2) MethodChannel hiç bağlı DEĞİLKEN (gerçek cihaz-dışı test ortamı),
//      `MissingPluginException` fırlar ve servis onu SESSİZCE yutar —
//      `updateToday()` asla hata fırlatmaz.
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('home_widget');

  late AppDatabase db;
  late RoutineRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = RoutineRepository(db);
  });

  tearDown(() async {
    await db.close();
    // Sızıntı olmasın — sonraki teste her zaman temiz kanal durumu bırak.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
      'updateToday — 2 rutinden 1 tamamlandığında "1/2" özetini home_widget '
      'kanalına iletir (fake platform kanalı)', () async {
    final recorded = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      recorded.add(call);
      return true;
    });

    final aId = await repo.createCustom(
      name: 'Meditasyon',
      moduleType: 'life',
      frequency: 'Her gün',
    );
    await repo.createCustom(
      name: 'Koşu',
      moduleType: 'health',
      frequency: 'Her gün',
    );
    await repo.markCompleted(aId, DateTime.now());

    final service = HomeWidgetService(repo);
    await service.updateToday();

    final saveSummary = recorded.firstWhere(
      (c) => c.method == 'saveWidgetData' && c.arguments['id'] == 'summary',
    );
    expect(saveSummary.arguments['data'], contains('1/2'));

    final saveDate = recorded.firstWhere(
      (c) => c.method == 'saveWidgetData' && c.arguments['id'] == 'date',
    );
    expect(saveDate.arguments['data'], isNotEmpty);

    final update = recorded.firstWhere((c) => c.method == 'updateWidget');
    expect(update.arguments['android'], 'TodayWidgetProvider');
  });

  test(
      'updateToday — planlı rutin yokken boş-durum metnini iletir', () async {
    final recorded = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      recorded.add(call);
      return true;
    });

    final service = HomeWidgetService(repo);
    await service.updateToday();

    final saveSummary = recorded.firstWhere(
      (c) => c.method == 'saveWidgetData' && c.arguments['id'] == 'summary',
    );
    // Test harness sistem locale'i (flutter_test varsayılanı EN) — servis
    // gerçek cihazda kullanıcının sistem diline göre TR/EN seçer
    // (bkz. widget_summary_test.dart, o mantığı locale parametresiyle
    // izole test eder). Burada üretimin boş-durum yolunu ucundan uca
    // (repo → servis → platform kanalı) doğruluyoruz.
    expect(saveSummary.arguments['data'], 'No routines planned today');
  });

  test(
      'updateToday — platform kanalı hiç bağlı değilken '
      '(MissingPluginException) sessizce yutulur, hata fırlatmaz', () async {
    // Handler kasıtlı olarak KURULMADI — flutter_test varsayılanı, kayıtlı
    // olmayan her kanal çağrısında MissingPluginException fırlatır.
    await repo.createCustom(
      name: 'Meditasyon',
      moduleType: 'life',
      frequency: 'Her gün',
    );

    final service = HomeWidgetService(repo);

    await expectLater(service.updateToday(), completes);
  });
}
