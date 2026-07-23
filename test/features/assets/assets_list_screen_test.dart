// v2 L5 WP2 — Varlıklar listesi render sözleşmesi: boş durumda EmptyState +
// CTA, doluysa varlık adı satırı görünür.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/assets_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late AssetsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = AssetsRepository(db);
  });
  tearDown(() async => db.close());

  Future<void> pumpScreen(WidgetTester tester) async {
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
          home: AssetsListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('boş durumda EmptyState + CTA görünür', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Henüz varlık yok. İlkini ekle — bir araç, beyaz eşya '
            'ya da takip etmek istediğin başka bir şey.'),
        findsOneWidget);
    expect(find.text('Varlık ekle'), findsWidgets);
  });

  testWidgets('1 varlıkla ad satırı görünür', (tester) async {
    await repo.upsertAsset(name: 'Honda Civic', kind: 'vehicle');

    await pumpScreen(tester);

    expect(find.text('Honda Civic'), findsOneWidget);
  });
}
