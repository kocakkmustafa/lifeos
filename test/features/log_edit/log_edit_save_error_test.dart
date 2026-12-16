// LIFE-099c2b7-hata — tek yazma kapısı günlüğe yazdıktan sonra StateError
// atarsa kayıt düzenleme ekranı bunu yutmaz: ekran kapanmaz, `genericError`
// liveRegion semantiğiyle görünür, kullanıcı tekrar deneyebilir.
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

const _tracker = Tracker(
  id: 'tr-1',
  title: 'Meditasyon',
  icon: 'check',
  colorHex: '#2196F3',
  sortOrder: 0,
  isArchived: false,
  pinnedRank: 0,
  valueType: TrackerValueType.boolean,
  unit: '',
  createdAtEpochMs: 0,
  updatedAtEpochMs: 0,
);

const _numTracker = Tracker(
  id: 'tr-2',
  title: 'Su',
  icon: 'water_drop',
  colorHex: '#2196F3',
  sortOrder: 1,
  isArchived: false,
  pinnedRank: 1,
  valueType: TrackerValueType.numeric,
  unit: 'ml',
  createdAtEpochMs: 0,
  updatedAtEpochMs: 0,
);

/// İzci adımının yazımı Exception atar; kapı günlüğe yazar, telafi eder
/// (rolledBack) ve StateError fırlatır.
class _BoomData extends TrackerHiveExecutor {
  _BoomData() : super(others: FakeExecutor());

  @override
  Future<void> write(StoreKind store, String target, Map<String, Object?> p) =>
      throw Exception('SECRET-DETAIL-12345');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;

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
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: _BoomData(),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  Widget app(Widget screen) {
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
        categoriesProvider.overrideWithValue([_tracker, _numTracker]),
        pinnedTrackersProvider.overrideWithValue([_tracker, _numTracker]),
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

  void expectErrorShown(WidgetTester tester) {
    const msg = 'Something went wrong. Please try again.';
    expect(find.text(msg), findsOneWidget);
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

  testWidgets('log_edit kaydet: kapı hatası → ekran kapanmaz, hata görünür', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    // Ekranın mevcut, bu işten bağımsız ListTile/DecoratedBox yerleşim uyarısı.
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exceptionAsString().contains('ListTile background color')) return;
      prev?.call(d);
    };
    addTearDown(() => FlutterError.onError = prev);
    await tester.pumpWidget(app(const LogEditScreen(dateKey: '2026-12-15')));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(LogEditScreen), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pump();
    final save = find.byType(ElevatedButton);
    await tester.ensureVisible(save);
    await tester.runAsync(() async {
      await tester.tap(save);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(LogEditScreen), findsOneWidget);
    expectErrorShown(tester);
    handle.dispose();
  });

  testWidgets(
    'quick_add tek ekle: kapı hatası → hata görünür, satır temizlenmez',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const QuickAddScreen()));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '250');
      await tester.pump();
      final add = find.widgetWithText(FilledButton, 'Add').last;
      await tester.ensureVisible(add);
      await tester.runAsync(() async {
        await tester.tap(add);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expectErrorShown(tester);
      expect(find.text('250'), findsOneWidget);
      handle.dispose();
    },
  );
}
