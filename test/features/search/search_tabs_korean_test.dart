// L2-195: in Korean the three search tabs stand side by side, whole, and are
// three different words.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:lifeos/features/search/search_screen.dart';

import '../../layout/layout_harness.dart';

/// The phone's own Latin letters and figures; the test font draws them as
/// wide as Hangul, which no phone does. Hangul stays one square a letter.
Future<void> _loadRoboto() async {
  final file = File(
    '${Platform.environment['FLUTTER_ROOT']}'
    '/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  final bytes = await file.readAsBytes();
  await (FontLoader(
    'Roboto',
  )..addFont(Future.value(bytes.buffer.asByteData()))).load();
}

void main() {
  setUpAll(_loadRoboto);

  testWidgets('[ko] the tabs are 기록, 내역 and 카테고리, side by side', (
    tester,
  ) async {
    phone(tester, const Size(375, 667));
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          searchDataProvider.overrideWith(
            (ref) async => const SearchData(categories: [], entries: []),
          ),
          recordHitsProvider.overrideWith((ref) async => const []),
        ],
        child: const MaterialApp(
          locale: Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SearchScreen(recordSearch: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final tabs = find.descendant(
      of: find.byType(TabBar),
      matching: find.byType(Text),
    );
    expect(
      [for (final t in tester.widgetList<Text>(tabs)) t.data],
      ['내역(0)', '기록(0)', '카테고리(0)'],
    );
    final at = [for (var i = 0; i < 3; i++) tester.getRect(tabs.at(i))];
    expect(at[1].center.dy, at[0].center.dy);
    expect(at[2].center.dy, at[0].center.dy);
    expect(at[1].left, greaterThan(at[0].right));
    expect(at[2].left, greaterThan(at[1].right));
    expect(cutText(tester), isEmpty);
    expect(thrown(tester), isEmpty);
  });
}
