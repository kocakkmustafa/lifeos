// LIFE-099c2b7-hata — tek yazma kapısı günlüğe yazdıktan sonra StateError
// atarsa kayıt düzenleme ve hızlı ekleme ekranları bunu yutmaz: ekran
// kapanmaz, `genericError` liveRegion semantiğiyle görünür, kullanıcı tekrar
// deneyebilir. Kısmi başarıda yenileme yapılır; Error türleri yayılır.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/log_edit/log_edit_screen.dart';
import 'package:lifeos/features/quick_add/presentation/quick_add_provider.dart';
import 'package:lifeos/features/quick_add/quick_add_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

Tracker _t(String id, TrackerValueType type, int rank) => Tracker(
  id: id,
  title: 'T-$id',
  icon: 'check',
  colorHex: '#2196F3',
  sortOrder: rank,
  isArchived: false,
  pinnedRank: rank,
  valueType: type,
  unit: type == TrackerValueType.numeric ? 'ml' : '',
  scaleMin: type == TrackerValueType.scale ? 3 : null,
  scaleMax: type == TrackerValueType.scale ? 8 : null,
  createdAtEpochMs: 0,
  updatedAtEpochMs: 0,
);

const _msg = 'Something went wrong. Please try again.';

/// Belirli izcilerin yazımı atar; kapı günlüğe yazar, telafi eder ve
/// StateError fırlatır. Diğerleri gerçekten yazılır.
class _FlakyData extends TrackerHiveExecutor {
  _FlakyData() : super(others: FakeExecutor());

  final Set<String> failIds = {};
  int writes = 0;

  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> p,
  ) async {
    if (failIds.contains(p['trackerId'])) {
      throw Exception('SECRET-DETAIL-12345');
    }
    writes++;
    return super.write(store, target, p);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late _FlakyData data;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_log_err_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    data = _FlakyData();
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: data,
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    await db.close();
    DeviceIdService.debugBeforeHivePersist = null;
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  Widget app(Widget screen, List<Tracker> trackers) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (c, s) => Scaffold(
            body: TextButton(
              onPressed: () => c.push('/edit'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(path: '/edit', builder: (c, s) => screen),
      ],
    );
    return ProviderScope(
      overrides: [
        categoriesProvider.overrideWithValue(trackers),
        pinnedTrackersProvider.overrideWithValue(trackers),
        categoryEntriesByDateProvider('2026-12-15').overrideWithValue(const []),
      ],
      child: MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  /// Gerçek async (Drift/Hive) bitene kadar [done] koşulunu yoklar.
  Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 300 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester,
    Widget screen,
    List<Tracker> trackers,
  ) async {
    // Ekranın mevcut, bu işten bağımsız ListTile/DecoratedBox yerleşim uyarısı.
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exceptionAsString().contains('ListTile background color')) return;
      prev?.call(d);
    };
    addTearDown(() => FlutterError.onError = prev);
    await tester.pumpWidget(app(screen, trackers));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  void expectErrorShown(WidgetTester tester) {
    expect(find.text(_msg), findsOneWidget);
    expect(find.textContaining('SECRET-DETAIL'), findsNothing);
    // SnackBar kendisi de liveRegion olduğundan birleşik düğüm ayırt etmez:
    // metni doğrudan saran Semantics'in liveRegion'ı aranır.
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.liveRegion == true &&
              w.child is Text,
        ),
      ),
      findsOneWidget,
    );
  }

  int refresh(WidgetTester tester, Type of) => ProviderScope.containerOf(
    tester.element(find.byType(of).first),
  ).read(appRefreshProvider);

  Future<void> tapSave(WidgetTester tester, {int times = 1}) async {
    final save = find.byType(ElevatedButton);
    await tester.ensureVisible(save);
    await tester.runAsync(() async {
      for (var i = 0; i < times; i++) {
        await tester.tap(save);
      }
    });
  }

  /// Düğme işleyicisinin yakalanmamış asenkron hatasını toplar (yayılan Error).
  Future<Object?> tapExpectingUncaught(WidgetTester tester, Finder f) async {
    Object? caught;
    await tester.runAsync(() async {
      runZonedGuarded(() => unawaited(tester.tap(f)), (e, _) => caught ??= e);
      for (var i = 0; i < 300 && caught == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    return caught;
  }

  final bools = [
    _t('tr-1', TrackerValueType.boolean, 0),
    _t('tr-3', TrackerValueType.boolean, 1),
  ];

  testWidgets('log_edit kaydet: kapı hatası → ekran kapanmaz, hata görünür', (
    tester,
  ) async {
    data.failIds.addAll({'tr-1', 'tr-3'});
    await open(tester, const LogEditScreen(dateKey: '2026-12-15'), bools);
    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pump();
    await tapSave(tester);
    await pumpUntil(tester, () => find.text(_msg).evaluate().isNotEmpty);

    expect(find.byType(LogEditScreen), findsOneWidget);
    expectErrorShown(tester);
  });

  testWidgets('log_edit kısmi başarı: 1. kayıt depoda, ekran açık, hata '
      'görünür, yenileme yapıldı', (tester) async {
    data.failIds.add('tr-3');
    await open(tester, const LogEditScreen(dateKey: '2026-12-15'), bools);
    await tester.tap(find.byType(SwitchListTile).at(0));
    await tester.tap(find.byType(SwitchListTile).at(1));
    await tester.pump();
    final before = refresh(tester, LogEditScreen);
    await tapSave(tester);
    await pumpUntil(tester, () => find.text(_msg).evaluate().isNotEmpty);

    expect(find.byType(LogEditScreen), findsOneWidget);
    expectErrorShown(tester);
    expect(HiveService.readTrackerEntries(), hasLength(1));
    expect(refresh(tester, LogEditScreen), before + 1);
  });

  testWidgets('log_edit hata yokken: başarı yolu (onSave → ekran kapanır)', (
    tester,
  ) async {
    await open(tester, const LogEditScreen(dateKey: '2026-12-15'), bools);
    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pump();
    await tapSave(tester);
    await pumpUntil(
      tester,
      () => find.byType(LogEditScreen).evaluate().isEmpty,
    );

    expect(find.byType(LogEditScreen), findsNothing);
    expect(find.text(_msg), findsNothing);
    expect(HiveService.readTrackerEntries(), hasLength(1));
  });

  testWidgets('log_edit çift basış: kaydet sürerken ikinci basış yok sayılır', (
    tester,
  ) async {
    await open(tester, const LogEditScreen(dateKey: '2026-12-15'), bools);
    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pump();
    await tapSave(tester, times: 2);
    await pumpUntil(
      tester,
      () => find.byType(LogEditScreen).evaluate().isEmpty,
    );

    expect(HiveService.readTrackerEntries(), hasLength(1));
    // Aynı anahtara iki yazım da tek satır bırakır; kapıya giden yazım
    // sayısı korumanın asıl kanıtıdır.
    expect(data.writes, 1);
  });

  testWidgets('log_edit: Error türü (ArgumentError) yakalanmaz, yayılır', (
    tester,
  ) async {
    armProgrammingError();
    await open(tester, const LogEditScreen(dateKey: '2026-12-15'), bools);
    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pump();
    final save = find.byType(ElevatedButton);
    await tester.ensureVisible(save);
    final thrown = await tapExpectingUncaught(tester, save);
    await tester.pumpAndSettle();

    expect(thrown, isA<ArgumentError>());
    expect(find.text(_msg), findsNothing);
  });

  testWidgets('quick_add tek ekle: kapı hatası → hata görünür, satır '
      'temizlenmez', (tester) async {
    final nums = [_t('tr-2', TrackerValueType.numeric, 0)];
    data.failIds.add('tr-2');
    await open(tester, const QuickAddScreen(), nums);
    await tester.enterText(find.byType(TextField).first, '250');
    await tester.pump();
    final add = find.widgetWithText(FilledButton, 'Add').last;
    await tester.ensureVisible(add);
    await tester.runAsync(() => tester.tap(add));
    await pumpUntil(tester, () => find.text(_msg).evaluate().isNotEmpty);

    expectErrorShown(tester);
    expect(find.text('250'), findsOneWidget);
  });

  testWidgets('quick_add addAll kısmi başarı: writeFailed, önceki başarılar '
      'entryIds içinde, başarılı satır temizlenir, hatalı satır kalır', (
    tester,
  ) async {
    final nums = [
      _t('tr-2', TrackerValueType.numeric, 0),
      _t('tr-4', TrackerValueType.numeric, 1),
    ];
    data.failIds.add('tr-4');
    await open(tester, const QuickAddScreen(), nums);
    await tester.enterText(find.byType(TextField).at(0), '111');
    await tester.enterText(find.byType(TextField).at(1), '222');
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(QuickAddScreen)),
    );
    final ctl = container.read(quickAddControllerProvider.notifier);
    late QuickAddBatchResult result;
    await tester.runAsync(() async {
      result = await ctl.addAll(trackers: nums, date: DateTime(2026, 12, 15));
    });
    await tester.pumpAndSettle();

    expect(result.writeFailed, isTrue);
    expect(result.entryIds, hasLength(1));
    expect(HiveService.readTrackerEntries(), hasLength(1));
    expect(find.text('111'), findsNothing);
    expect(find.text('222'), findsOneWidget);
  });

  testWidgets('quick_add: Error türü (ArgumentError) yakalanmaz, yayılır', (
    tester,
  ) async {
    armProgrammingError();
    final nums = [_t('tr-2', TrackerValueType.numeric, 0)];
    await open(tester, const QuickAddScreen(), nums);
    await tester.enterText(find.byType(TextField).first, '250');
    await tester.pump();
    final add = find.widgetWithText(FilledButton, 'Add').last;
    await tester.ensureVisible(add);
    final thrown = await tapExpectingUncaught(tester, add);
    await tester.pumpAndSettle();

    expect(thrown, isA<ArgumentError>());
    expect(find.text(_msg), findsNothing);
  });

  // Sayısal / ölçek / metin diyalog kaydet yolları.
  for (final type in [
    TrackerValueType.numeric,
    TrackerValueType.scale,
    TrackerValueType.text,
  ]) {
    for (final fail in [true, false]) {
      testWidgets(
        'log_edit ${type.name} diyaloğu: '
        '${fail ? "hata → genericError, yenileme yok" : "başarı → kayıt + yenileme"}',
        (tester) async {
          final tracker = _t('tr-d', type, 0);
          if (fail) data.failIds.add('tr-d');
          await open(tester, const LogEditScreen(dateKey: '2026-12-15'), [
            tracker,
          ]);
          final tile = find.byKey(const ValueKey('tr-d'));
          await tester.ensureVisible(tile);
          await tester.tap(tile);
          await tester.pumpAndSettle();
          if (type != TrackerValueType.scale) {
            await tester.enterText(
              find.descendant(
                of: find.byType(AlertDialog),
                matching: find.byType(TextField),
              ),
              type == TrackerValueType.text ? 'merhaba' : '5',
            );
          }
          final before = refresh(tester, LogEditScreen);
          await tester.runAsync(
            () => tester.tap(find.widgetWithText(FilledButton, 'Save')),
          );
          await pumpUntil(
            tester,
            () => fail
                ? find.text(_msg).evaluate().isNotEmpty
                : refresh(tester, LogEditScreen) > before,
          );
          // Diyalog kapanınca kayıt, testin sahte (fake async) bölgesinde
          // başlar; kutunun dosya yazımı o bölgede bekler ve tearDown'daki
          // Hive.close() sonsuza dek takılır. Yazımı gerçek bölgede boşalt
          // (aynı kutuya flush, yazım kilidini sırayla bekler).
          await tester.runAsync(
            () => Hive.box<Map>('lifeos_category_entries').flush(),
          );

          expect(find.byType(LogEditScreen), findsOneWidget);
          if (fail) {
            expectErrorShown(tester);
            expect(HiveService.readTrackerEntries(), isEmpty);
            expect(refresh(tester, LogEditScreen), before);
          } else {
            expect(find.text(_msg), findsNothing);
            expect(HiveService.readTrackerEntries(), hasLength(1));
            expect(refresh(tester, LogEditScreen), before + 1);
          }
          await tester.pumpWidget(const SizedBox());
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)),
          );
        },
      );
    }
  }

  // quick_add ekranı: "Hepsini ekle" ve satır yolları.
  Future<void> tapText(WidgetTester tester, String label) async {
    final f = find.text(label);
    await tester.ensureVisible(f);
    await tester.runAsync(() => tester.tap(f));
  }

  testWidgets('quick_add "Add All Filled" kısmi hata: hata görünür, önceki '
      'başarı için yenileme yapılır', (tester) async {
    final nums = [
      _t('tr-2', TrackerValueType.numeric, 0),
      _t('tr-4', TrackerValueType.numeric, 1),
    ];
    data.failIds.add('tr-4');
    await open(tester, const QuickAddScreen(), nums);
    await tester.enterText(find.byType(TextField).at(0), '111');
    await tester.enterText(find.byType(TextField).at(1), '222');
    await tester.pump();
    final before = refresh(tester, QuickAddScreen);
    await tapText(tester, 'Add All Filled');
    await pumpUntil(tester, () => find.text(_msg).evaluate().isNotEmpty);

    expect(find.text(_msg), findsOneWidget);
    expect(HiveService.readTrackerEntries(), hasLength(1));
    expect(refresh(tester, QuickAddScreen), before + 1);
  });

  testWidgets('quick_add "Add All Filled": hiçbir şey dolu değil → bilgi '
      'mesajı', (tester) async {
    final nums = [_t('tr-2', TrackerValueType.numeric, 0)];
    await open(tester, const QuickAddScreen(), nums);
    await tapText(tester, 'Add All Filled');
    await pumpUntil(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text(_msg), findsNothing);
    expect(HiveService.readTrackerEntries(), isEmpty);
  });

  testWidgets('quick_add "Add All Filled" başarı + geçersiz satır: kayıt '
      'yapılır, geri al ve geçersiz sayı mesajı', (tester) async {
    final trackers = [
      _t('tr-2', TrackerValueType.numeric, 0),
      _t('tr-5', TrackerValueType.scale, 1),
    ];
    await open(tester, const QuickAddScreen(), trackers);
    await tester.enterText(find.byType(TextField).at(0), '10');
    await tester.enterText(find.byType(TextField).at(1), '99');
    await tester.pump();
    final before = refresh(tester, QuickAddScreen);
    await tapText(tester, 'Add All Filled');
    await pumpUntil(tester, () => refresh(tester, QuickAddScreen) > before);

    expect(HiveService.readTrackerEntries(), hasLength(1));
    expect(find.text('Invalid number'), findsWidgets);
    expect(refresh(tester, QuickAddScreen), before + 1);
    expect(find.text(_msg), findsNothing);
  });

  testWidgets('quick_add boolean satır: anahtar kapalıyken Add → satır '
      'hatası ve SnackBar, kayıt yok', (tester) async {
    final trackers = [_t('tr-b', TrackerValueType.boolean, 0)];
    await open(tester, const QuickAddScreen(), trackers);
    final add = find.widgetWithText(FilledButton, 'Add').last;
    await tester.ensureVisible(add);
    await tester.runAsync(() => tester.tap(add));
    await pumpUntil(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);

    expect(find.text('Toggle to add'), findsWidgets);
    expect(find.text(_msg), findsNothing);
    expect(HiveService.readTrackerEntries(), isEmpty);
  });
}

/// Kapının DIŞINDA (cihaz kimliği üretimi) bir `Error` fırlatır: kapı bunu
/// sarmalamadan çağırana ulaşır. Kimlik önbelleği ve güvenli depo boş olmalı.
void armProgrammingError() {
  FlutterSecureStorage.setMockInitialValues({});
  DeviceIdService.debugResetCacheForTesting();
  DeviceIdService.debugBeforeHivePersist = () =>
      throw ArgumentError('programming error');
}
