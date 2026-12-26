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
import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/home_widget_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('home_widget');

  late AppDatabase db;
  late RoutineRepository repo;

  // Production initializes all locale date symbols in main() before the
  // widget is ever updated; the fixture does the same.
  setUpAll(() => initializeDateFormatting());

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

  test('updateToday — 2 rutinden 1 tamamlandığında "1/2" özetini home_widget '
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

  test('updateToday — planlı rutin yokken boş-durum metnini iletir', () async {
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

  test('updateToday — platform kanalı hiç bağlı değilken '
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

  test('REGRESYON (2026-07-24 canlı-sim bulgusu): homeWidgetWiringOverrides '
      'ile mutasyon-anı kancası CircularDependencyError fırlatmadan widget '
      'yazımını tetikler', () async {
    // Gerçek üretim grafiği: homeWidgetServiceProvider repo'yu watch'lıyor,
    // repo'nun onMutated kancası da servisi okuyor. Kanca ref.read ile
    // kurulursa Riverpod her mutasyonda CircularDependencyError fırlatır —
    // widget yalnız boot'ta güncellenir, mutasyon-anı güncellemesi sessizce
    // ölür (iOS simülatör canlı testinde yakalandı; Android'i de etkiliyordu).
    // Fix: kanca ref.container.read kullanır (bağımlılık kenarı kurmaz).
    final recorded = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          recorded.add(call);
          return true;
        });

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final memDb = AppDatabase.forTesting(NativeDatabase.memory());
          ref.onDispose(memDb.close);
          return memDb;
        }),
        ...homeWidgetWiringOverrides,
      ],
    );
    addTearDown(container.dispose);

    // Boot yolu (main.dart:336'nın simülasyonu) — servis önce kök'ten okunur.
    await container.read(homeWidgetServiceProvider).updateToday();
    recorded.clear();

    // Mutasyon yolu: createCustom + markCompleted onMutated'ı tetikler.
    final hookedRepo = container.read(routineRepositoryProvider);
    final id = await hookedRepo.createCustom(
      name: 'Meditasyon',
      moduleType: 'life',
      frequency: 'Her gün',
    );
    await hookedRepo.markCompleted(id, DateTime.now());

    // Kanca unawaited koşuyor — mikro-görev kuyruğunun boşalmasını bekle.
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    final summaryWrites = recorded
        .where(
          (c) => c.method == 'saveWidgetData' && c.arguments['id'] == 'summary',
        )
        .toList();
    expect(
      summaryWrites,
      isNotEmpty,
      reason:
          'onMutated kancası widget yazımını tetiklemedi — '
          'CircularDependencyError geri mi geldi?',
    );
    expect(summaryWrites.last.arguments['data'], contains('1/1'));
  });

  test('clear (LIFEOS-P0-03) — nulls both widget keys and redraws, so a '
      'deleted account leaves a blank widget instead of stale data', () async {
    final recorded = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          recorded.add(call);
          return true;
        });

    final service = HomeWidgetService(repo);
    await service.clear();

    final saveSummary = recorded.firstWhere(
      (c) => c.method == 'saveWidgetData' && c.arguments['id'] == 'summary',
    );
    expect(saveSummary.arguments['data'], isNull);

    final saveDate = recorded.firstWhere(
      (c) => c.method == 'saveWidgetData' && c.arguments['id'] == 'date',
    );
    expect(saveDate.arguments['data'], isNull);

    final update = recorded.firstWhere((c) => c.method == 'updateWidget');
    expect(update.arguments['android'], 'TodayWidgetProvider');
  });

  group('YENİ-32 gecikmiş yazım yarışı', () {
    late List<MethodCall> recorded;

    setUp(() {
      recorded = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            recorded.add(call);
            return true;
          });
    });

    tearDown(() => ScopeService.setCurrentUserId(null));

    List<MethodCall> dataWrites() =>
        recorded.where((c) => c.method == 'saveWidgetData').toList();

    test('silme temizliği veri okuması sırasında koşarsa gecikmiş güncelleme '
        'paylaşılan depoya YAZMAZ', () async {
      await repo.createCustom(
        name: 'Meditasyon',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final gate = Completer<void>();
      final reached = Completer<void>();
      final service = HomeWidgetService(
        repo,
        afterRead: () {
          reached.complete();
          return gate.future;
        },
      );

      final pending = service.updateToday();
      await reached.future;
      await service.clear(); // hesap silme temizliği
      recorded.clear(); // yalnız temizliğin null yazımları sayılmasın
      gate.complete();
      await pending;

      expect(dataWrites(), isEmpty);
      expect(recorded.where((c) => c.method == 'updateWidget'), isEmpty);
    });

    test(
      'hesap A güncellemesi beklerken B\'ye geçilirse A verisi yazılmaz',
      () async {
        ScopeService.setCurrentUserId('A');
        await repo.createCustom(
          name: 'Meditasyon',
          moduleType: 'life',
          frequency: 'Her gün',
        );
        final gate = Completer<void>();
        final reached = Completer<void>();
        final service = HomeWidgetService(
          repo,
          afterRead: () {
            reached.complete();
            return gate.future;
          },
        );

        final pending = service.updateToday();
        await reached.future;
        ScopeService.setCurrentUserId('B');
        gate.complete();
        await pending;

        expect(dataWrites(), isEmpty);
      },
    );

    bool wroteNullSummary() => dataWrites().any(
      (c) => c.arguments['id'] == 'summary' && c.arguments['data'] == null,
    );
    bool wroteSummaryValue() => dataWrites().any(
      (c) => c.arguments['id'] == 'summary' && c.arguments['data'] != null,
    );

    test(
      '(a) A→B değişiminde clear çağrılır ve B için güncelleme tetiklenir',
      () async {
        final sync = WidgetAccountSync(
          () => HomeWidgetService(repo),
          initialUserId: 'A',
        );
        await sync.onUserChanged('B');
        expect(wroteNullSummary(), isTrue);
        expect(wroteSummaryValue(), isTrue);
        // temizlik güncellemeden ÖNCE
        final firstSummary = dataWrites().firstWhere(
          (c) => c.arguments['id'] == 'summary',
        );
        expect(firstSummary.arguments['data'], isNull);
      },
    );

    test('(b) A→null çıkışta clear çağrılır, güncelleme yazılmaz', () async {
      final sync = WidgetAccountSync(
        () => HomeWidgetService(repo),
        initialUserId: 'A',
      );
      await sync.onUserChanged(null);
      expect(wroteNullSummary(), isTrue);
      expect(wroteSummaryValue(), isFalse);
    });

    test(
      '(c) aynı kimlik tekrarında (token yenileme) hiçbir şey yapılmaz',
      () async {
        final sync = WidgetAccountSync(
          () => HomeWidgetService(repo),
          initialUserId: 'A',
        );
        await sync.onUserChanged('A');
        expect(recorded, isEmpty);
      },
    );

    test('(d) summary yazıldıktan sonra sahip değişirse clear widget\'ı '
        'tamamen temizler (yarım veri kalmaz)', () async {
      ScopeService.setCurrentUserId('A');
      await repo.createCustom(
        name: 'Meditasyon',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final gate = Completer<void>();
      final reached = Completer<void>();
      var blocked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            recorded.add(call);
            if (call.method == 'saveWidgetData' &&
                call.arguments['id'] == 'summary' &&
                call.arguments['data'] != null &&
                !blocked) {
              blocked = true;
              reached.complete();
              await gate.future;
            }
            return true;
          });
      final service = HomeWidgetService(repo);
      final pending = service.updateToday();
      await reached.future; // summary yazımı uçuşta
      ScopeService.setCurrentUserId('B');
      await WidgetAccountSync(
        () => service,
        initialUserId: 'A',
      ).onUserChanged(null);
      gate.complete();
      await pending;

      // date'e hiç değer yazılmadı; son summary yazımı temizliğin null'ı.
      expect(
        dataWrites().where(
          (c) => c.arguments['id'] == 'date' && c.arguments['data'] != null,
        ),
        isEmpty,
      );
      final summaries = dataWrites()
          .where((c) => c.arguments['id'] == 'summary')
          .toList();
      expect(summaries.last.arguments['data'], isNull);
    });

    test('REGRESYON: yarış yokken güncelleme yazar', () async {
      ScopeService.setCurrentUserId('A');
      await repo.createCustom(
        name: 'Meditasyon',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final service = HomeWidgetService(repo, afterRead: () async {});
      await service.updateToday();

      expect(
        dataWrites().map((c) => c.arguments['id']),
        containsAll(['summary', 'date']),
      );
      expect(recorded.where((c) => c.method == 'updateWidget'), isNotEmpty);
    });
  });

  test('clear — platform kanalı hiç bağlı değilken sessizce yutulur, hata '
      'fırlatmaz (updateToday ile aynı tolerans sözleşmesi)', () async {
    final service = HomeWidgetService(repo);
    await expectLater(service.clear(), completes);
  });
}
