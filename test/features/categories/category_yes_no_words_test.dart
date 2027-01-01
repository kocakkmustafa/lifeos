// L2-195: a yes/no category says its answers in the app's words: Evet and
// Hayır, Ja and Nein.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/categories/category_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../layout/layout_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late String id;
  final cipher = HiveAesCipher(List.generate(32, (i) => i + 1));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('yes_no_words_');
    await HiveService.initForTesting(dir.path, cipher: cipher);
    id = await TrackerWriter.createTracker(
      title: 'Walk',
      unit: 'count',
      valueType: TrackerValueType.boolean,
    );
    for (final (day, value) in [(1, true), (2, false)]) {
      await TrackerEntryWriter.addEntryWithId(
        trackerId: id,
        occurredAt: DateTime.now().subtract(Duration(days: day)),
        valueBool: value,
      );
    }
  });
  tearDown(() async {
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    await dir.delete(recursive: true);
  });

  for (final (lang, yes, no) in [
    ('tr', 'Evet', 'Hayır'),
    ('de', 'Ja', 'Nein'),
  ]) {
    testWidgets('[$lang] the records say $yes and $no', (tester) async {
      phone(tester, const Size(390, 2400));
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(brightness: Brightness.light),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CategoryDetailScreen(categoryId: id),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(yes), findsOneWidget);
      expect(find.text(no), findsOneWidget);
      if (lang == 'tr') {
        // The type of the category is said in the same words.
        expect(find.textContaining('$yes/$no'), findsOneWidget);
        expect(find.textContaining('Boolean'), findsNothing);
      }
    });
  }
}
