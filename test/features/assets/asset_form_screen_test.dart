// v2 L5 WP2 — Varlık formu sözleşmesi: kind=vehicle iken araç-özel alanlar
// görünür, appliance seçilince kaybolur; ad boş kaydet validasyon gösterir.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/asset_form_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late AssetsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = AssetsRepository(db);
  });
  tearDown(() async => db.close());

  Future<void> pumpForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [assetsRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AssetFormScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
      'kind=vehicle iken araç alanları görünür, appliance seçilince kaybolur',
      (tester) async {
    await pumpForm(tester);

    expect(find.text('Marka'), findsOneWidget);
    expect(find.text('Model'), findsOneWidget);
    expect(find.text('Kilometre (km)'), findsOneWidget);

    await tester.tap(find.text('Beyaz eşya'));
    await tester.pumpAndSettle();

    expect(find.text('Marka'), findsNothing);
    expect(find.text('Model'), findsNothing);
    expect(find.text('Kilometre (km)'), findsNothing);
  });

  testWidgets('ad boş kaydet → validasyon gösterir', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Ad zorunludur'), findsOneWidget);
  });
}
