// LIFE-UI-05 Varlık-A: Varlıklar listesi, ayrıntı ve ekleme geçidi.
// Form yok (TextField/FormField/BottomSheet), dürüstlük ("Sohbette sor"),
// 12 pt alt sınır, %200 yazıda taşma yok, para ve tarih biçimi.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/asset_detail_screen.dart';
import 'package:lifeos/features/assets/screens/asset_form_screen.dart';
import 'package:lifeos/features/assets/screens/assets_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/life_kit.dart';

const _longName =
    'Çok uzun adlı ve garantisi yakında bitecek oturma odası televizyonu '
    'ile ses sistemi paketi';

void _expectMinFont(WidgetTester t) {
  for (final p in t.renderObjectList<RenderParagraph>(find.byType(RichText))) {
    final size = p.text.style?.fontSize;
    if (size != null && p.text.toPlainText().trim().isNotEmpty) {
      expect(size, greaterThanOrEqualTo(12), reason: p.text.toPlainText());
    }
  }
}

void main() {
  late AppDatabase db;
  late AssetsRepository repo;
  late List<String> pushed;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = AssetsRepository(db);
    pushed = [];
  });
  tearDown(() async => db.close());

  Future<void> pump(
    WidgetTester t,
    String initial, {
    String language = 'tr',
    double scale = 1,
    double width = 390,
    Brightness brightness = Brightness.light,
  }) async {
    t.view.physicalSize = Size(width, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(path: '/assets', builder: (_, _) => const AssetsListScreen()),
        GoRoute(
          path: '/assets/new',
          builder: (_, _) => const AssetFormScreen(),
        ),
        GoRoute(
          path: '/assets/:id',
          builder: (_, st) => AssetDetailScreen(id: st.pathParameters['id']!),
        ),
        GoRoute(
          path: '/assets/:id/edit',
          builder: (_, st) =>
              AssetFormScreen(assetId: st.pathParameters['id']!),
        ),
        GoRoute(
          path: '/chat',
          builder: (_, _) {
            pushed.add('/chat');
            return const Scaffold(body: Text('chat-page'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [assetsRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(
          routerConfig: router,
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(brightness: brightness),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: child!,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  void expectNoForm(WidgetTester t) {
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.byType(Form), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
  }

  void expectHonestChat(WidgetTester t) {
    expect(find.text('Sohbette sor'), findsOneWidget);
    expect(find.text('Sohbette ekle'), findsNothing);
    expect(find.text('Sohbette değiştir'), findsNothing);
    expect(find.text('Sohbette kur'), findsNothing);
    expect(find.text('Sohbette düzelt'), findsNothing);
  }

  testWidgets('liste boş: nötr metin, form yok, Sohbette sor', (t) async {
    await pump(t, '/assets');
    expect(find.text('Henüz varlık yok.'), findsOneWidget);
    expect(find.byType(LifeHeroCard), findsNothing);
    expectNoForm(t);
    expectHonestChat(t);
    await t.tap(find.byKey(const ValueKey('life-chat-link')));
    await t.pumpAndSettle();
    expect(pushed, ['/chat']);
  });

  testWidgets('liste dolu: kahraman sayı, yaklaşan iş, satırlar', (t) async {
    final id = await repo.upsertAsset(
      name: 'Araba',
      kind: 'vehicle',
      mileageKm: 68800,
      fuelType: 'gasoline',
    );
    await repo.upsertAsset(name: 'Bisiklet', kind: 'other');
    await repo.applyMaintenanceTemplates(id);
    await pump(t, '/assets');
    expect(find.text('Araba'), findsOneWidget);
    expect(find.text('Bisiklet'), findsOneWidget);
    expect(find.textContaining('68.800 km'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // kahraman: varlık sayısı
    expectNoForm(t);
    expectHonestChat(t);
    _expectMinFont(t);
    await t.tap(find.text('Bisiklet'));
    await t.pumpAndSettle();
    expect(find.byType(AssetDetailScreen), findsOneWidget);
  });

  testWidgets('ekleme ve düzenleme rotaları geçit: alan ve kaydet yok', (
    t,
  ) async {
    await pump(t, '/assets/new');
    expect(find.byType(AssetFormScreen), findsOneWidget);
    expect(find.text('Varlık ekleme ve düzenleme'), findsOneWidget);
    expect(find.text('Kaydet'), findsNothing);
    expectNoForm(t);
    expectHonestChat(t);

    final id = await repo.upsertAsset(name: 'Araba', kind: 'vehicle');
    await pump(t, '/assets/$id/edit');
    expect(find.byType(AssetFormScreen), findsOneWidget);
    expectNoForm(t);
    expectHonestChat(t);
  });

  testWidgets('ayrıntı: düzenle, sil, km güncelle, kayıt ekle düğmesi yok', (
    t,
  ) async {
    final id = await repo.upsertAsset(
      name: 'Araba',
      kind: 'vehicle',
      make: 'Honda',
      model: 'Civic',
      modelYear: 2019,
      mileageKm: 68800,
      fuelType: 'gasoline',
      purchaseCost: 1250000,
    );
    await repo.insertRecord(
      assetId: id,
      type: 'service',
      amount: 2400,
      date: DateTime(2026, 10, 14),
      odometerKm: 66000,
    );
    await pump(t, '/assets/$id');
    expect(find.text('Araba'), findsOneWidget);
    expect(find.text('68.800 km'), findsOneWidget);
    expect(find.text('−2.400 ₺'), findsOneWidget);
    expect(find.text('1.250.000 ₺'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.text('Kilometreyi güncelle'), findsNothing);
    expect(find.text('Kayıt ekle'), findsNothing);
    expect(find.byType(Dismissible), findsNothing);
    expectNoForm(t);
    expectHonestChat(t);
    _expectMinFont(t);
  });

  testWidgets('ayrıntı: araç hatırlatmasız → şablon kur, boş kayıt metni', (
    t,
  ) async {
    final id = await repo.upsertAsset(
      name: 'Honda Civic',
      kind: 'vehicle',
      fuelType: 'gasoline',
    );
    await pump(t, '/assets/$id');
    expect(find.text('Bakım şablonlarını kur'), findsOneWidget);
    expect(find.text('Henüz kayıt yok.'), findsOneWidget);
    await t.tap(find.text('Bakım şablonlarını kur'));
    await t.pumpAndSettle();
    expect(await repo.getReminders(id), isNotEmpty);
  });

  testWidgets('ayrıntı: bulunamayan varlık nötr metin', (t) async {
    await pump(t, '/assets/yok');
    expect(find.text('Varlık bulunamadı.'), findsOneWidget);
  });

  for (final language in ['tr', 'en']) {
    for (final scale in [1.0, 2.0]) {
      for (final width in [320.0, 390.0]) {
        testWidgets('uzun ad taşmaz $language x$scale w$width', (t) async {
          final id = await repo.upsertAsset(
            name: _longName,
            kind: 'electronics',
            warrantyUntil: '2027-03-01',
            serialNo: 'SN-12345678901234567890',
          );
          await repo.insertRecord(
            assetId: id,
            type: 'repair',
            amount: 12430,
            date: DateTime(2026, 11, 2),
          );
          await pump(
            t,
            '/assets/$id',
            language: language,
            scale: scale,
            width: width,
          );
          expect(t.takeException(), isNull);
          await pump(
            t,
            '/assets',
            language: language,
            scale: scale,
            width: width,
          );
          expect(t.takeException(), isNull);
          await pump(
            t,
            '/assets/new',
            language: language,
            scale: scale,
            width: width,
          );
          expect(t.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('koyu temada çizilir, 12 pt altı yazı yok', (t) async {
    final id = await repo.upsertAsset(name: 'Araba', kind: 'vehicle');
    await pump(t, '/assets/$id', brightness: Brightness.dark);
    _expectMinFont(t);
    expect(t.takeException(), isNull);
  });
}
