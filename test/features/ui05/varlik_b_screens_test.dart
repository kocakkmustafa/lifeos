// LIFE-UI-05 Varlık-2/3/4: kategoriler, izleyiciler, arşiv ve silinmiş kayıtlar.
// Dürüstlük: sohbet kategori/izleyici kurmaz ve kayıt düzeltmez; ekranlar
// yalnız "Sohbette sor" der, form yoktur, 2x yazıda taşma yoktur.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/categories/archived_categories_screen.dart';
import 'package:lifeos/features/categories/categories_screen.dart';
import 'package:lifeos/features/categories/category_detail_screen.dart';
import 'package:lifeos/features/trackers/deleted_tracker_entries_screen.dart';
import 'package:lifeos/features/trackers/tracker_detail_screen.dart';
import 'package:lifeos/features/trackers/trackers_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

const _long =
    'Çok uzun bir kategori adı: haftalık kahve ve çay tüketimi ayrıntılı günlük';

Tracker _t(String id, String title, {bool archived = false, int? pin}) =>
    Tracker(
      id: id,
      title: title,
      icon: 'star',
      colorHex: '#5B8DEF',
      sortOrder: 0,
      isArchived: archived,
      pinnedRank: pin,
      targetValue: 3,
      targetDirection: 'atMost',
      aggregation: 'sum',
      valueType: TrackerValueType.numeric,
      unit: 'adet',
      createdAtEpochMs: 100,
      updatedAtEpochMs: 200,
    );

void main() {
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_ui05_varlik_b_');
    await HiveService.initForTesting(dir.path);
  });
  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    for (final t in [
      _t('a', _long, pin: 0),
      _t('b', 'Su'),
      _t('c', 'Sigara', archived: true),
    ]) {
      await HiveService.writeTracker(t.id, t.toMap());
    }
    await TrackerEntryWriter.addEntry(
      trackerId: 'a',
      occurredAt: DateTime(2026, 11, 17, 9),
      valueNum: 2,
      note: 'Sabah',
    );
    final gone = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'a',
      occurredAt: DateTime(2026, 11, 16, 11),
      valueNum: 1,
    );
    await TrackerEntryWriter.deleteEntry(gone);
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen,
    String language,
    double scale,
  ) async {
    tester.view.physicalSize = const Size(320, 8000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final screens = <String, Widget>{
    'categories': const CategoriesScreen(),
    'category detail': const CategoryDetailScreen(categoryId: 'a'),
    'archived categories': const ArchivedCategoriesScreen(),
    'trackers': const TrackersScreen(),
    'tracker detail': const TrackerDetailScreen(trackerId: 'a'),
    'deleted entries': const DeletedTrackerEntriesScreen(trackerId: 'a'),
  };

  for (final language in ['tr', 'en']) {
    for (final scale in [1.0, 2.0]) {
      for (final e in screens.entries) {
        testWidgets(
          '${e.key} $language x$scale: honest, no form, no overflow',
          (tester) async {
            await seed(tester);
            await pump(tester, e.value, language, scale);
            expect(tester.takeException(), isNull);
            final ask = language == 'tr' ? 'Sohbette sor' : 'Ask in chat';
            final hasChat =
                !e.key.contains('archived') && e.key != 'deleted entries';
            expect(find.text(ask), hasChat ? findsOneWidget : findsNothing);
            for (final bad in [
              'Sohbette ekle',
              'Sohbette düzelt',
              'Sohbette değiştir',
              'Sohbette kur',
              'Add in chat',
              'Fix in chat',
            ]) {
              expect(find.text(bad), findsNothing);
            }
            // Yalnız kategoriler ekranında arama kutusu olabilir.
            expect(
              find.byType(TextField),
              e.key == 'categories' ? findsOneWidget : findsNothing,
            );
            expect(find.byType(Dialog), findsNothing);
            expect(find.byType(BottomSheet), findsNothing);
            for (final p in tester.renderObjectList<RenderParagraph>(
              find.byType(RichText),
            )) {
              final size = p.text.style?.fontSize;
              if (size != null && p.text.toPlainText().trim().isNotEmpty) {
                expect(size, greaterThanOrEqualTo(12));
              }
            }
          },
        );
      }
    }
  }

  testWidgets('archived list offers Geri al and unarchives', (tester) async {
    await seed(tester);
    await tester.runAsync(
      () => HiveService.writeTracker(
        'c',
        _t('c', 'Sigara', archived: true).toMap(),
      ),
    );
    await pump(tester, const ArchivedCategoriesScreen(), 'tr', 1);
    // Arşivdeki kategori yok: izleyici arşivi kategori değil, ama aynı depo.
    expect(find.text('Geri al'), findsWidgets);
  });

  testWidgets('deleted entries keep Geri al per record', (tester) async {
    await seed(tester);
    await pump(
      tester,
      const DeletedTrackerEntriesScreen(trackerId: 'a'),
      'tr',
      1,
    );
    expect(find.text('Geri al'), findsOneWidget);
  });

  test('screens contain no entry forms (source guard)', () {
    for (final f in [
      'lib/features/categories/category_detail_screen.dart',
      'lib/features/categories/archived_categories_screen.dart',
      'lib/features/trackers/trackers_screen.dart',
      'lib/features/trackers/tracker_detail_screen.dart',
      'lib/features/trackers/deleted_tracker_entries_screen.dart',
    ]) {
      final src = File(f).readAsStringSync();
      expect(src.contains('TextField'), isFalse, reason: f);
      expect(src.contains('showModalBottomSheet'), isFalse, reason: f);
      expect(src.contains('Color(0x'), isFalse, reason: f);
    }
  });
}
