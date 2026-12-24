// v2 L5 WP2 — Varlık detayı sözleşmesi: araç + hatırlatmasız varlıkta bakım
// şablonu teklifi görünür; kayıt yoksa dürüst boş-metin görünür.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/asset_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late AssetsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = AssetsRepository(db);
  });
  tearDown(() async => db.close());

  testWidgets(
    'araç + hatırlatmasız → "Bakım şablonlarını kur" butonu ve boş kayıt '
    'metni görünür',
    (tester) async {
      final id = await repo.upsertAsset(
        name: 'Honda Civic',
        kind: 'vehicle',
        fuelType: 'gasoline',
      );

      tester.view.physicalSize = const Size(1170, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [assetsRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AssetDetailScreen(id: id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bakım şablonlarını kur'), findsOneWidget);
      expect(find.text('Henüz kayıt yok.'), findsOneWidget);
    },
  );
}
