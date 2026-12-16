// LIFE-019 (dördüncü küme): kategoriler (liste, arşiv, ayrıntı) ve rutinler
// (liste, ayrıntı, içgörüler) açık/koyu temada erişilebilirlik kılavuzları ve
// 2x metin ölçeğinde taşma yok. Ağ yok; kategori sağlayıcıları ve rutin deposu
// bellek içi sahte veriyle doldurulur (boş durum değil, gerçek satırlar).
// Karşıtlıkta deponun kararlı denetimi (stableTextContrastGuideline) kullanılır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/categories/archived_categories_screen.dart';
import 'package:lifeos/features/categories/categories_screen.dart';
import 'package:lifeos/features/categories/category_detail_screen.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/routines/routine_insights_screen.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/routines/widgets/routine_heatmap.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../support/stable_text_contrast_guideline.dart';

// ---- Sahte veri -----------------------------------------------------------

final _simdi = DateTime.now();
int _ms(DateTime d) => d.millisecondsSinceEpoch;

Tracker _kategori(
  String id,
  String baslik, {
  bool arsiv = false,
  TrackerValueType tur = TrackerValueType.numeric,
  String birim = 'adet',
}) => Tracker(
  id: id,
  title: baslik,
  icon: 'star',
  colorHex: '#5B8DEF',
  sortOrder: 0,
  isArchived: arsiv,
  targetValue: 3,
  targetDirection: 'atMost',
  aggregation: 'sum',
  valueType: tur,
  unit: birim,
  createdAtEpochMs: 100,
  updatedAtEpochMs: 200,
);

final _kategoriler = <Tracker>[
  _kategori('k1', 'Kahve tüketimi'),
  _kategori('k2', 'Uyku kalitesi', tur: TrackerValueType.scale, birim: ''),
  _kategori(
    'k3',
    'Meditasyon yaptım',
    tur: TrackerValueType.boolean,
    birim: '',
  ),
  _kategori('k4', 'Günlük not', tur: TrackerValueType.text, birim: ''),
  _kategori('k5', 'Eski alışkanlık', arsiv: true),
];

TrackerEntry _kayit(String id, int gunOnce, double deger, String not) =>
    TrackerEntry(
      id: id,
      trackerId: 'k1',
      occurredAt: _simdi.subtract(Duration(days: gunOnce)),
      entryDate: _simdi.subtract(Duration(days: gunOnce)),
      valueNum: deger,
      note: not,
      createdAtEpochMs: 100,
      updatedAtEpochMs: 100,
      isDeleted: false,
    );

final _kayitlar = <TrackerEntry>[
  _kayit('e1', 1, 2, 'Sabah kahvesi'),
  _kayit('e2', 2, 3, 'Öğleden sonra'),
];

final _planlar = <TrackerPlan>[
  TrackerPlan(
    id: 'p1',
    trackerId: 'k1',
    cadence: PlanCadence.weekly,
    title: 'Haftada en çok 15 fincan',
    body: 'Akşamları içme',
    createdAtEpochMs: _ms(_simdi),
    updatedAtEpochMs: _ms(_simdi),
  ),
];

Routine _rutin(String id, String ad, String modul) => Routine(
  id: id,
  moduleType: modul,
  name: ad,
  frequency: 'daily',
  frequencyType: 'daily',
  specificDays: '[]',
  critical: false,
  streakType: 'flexible',
  createdAt: _simdi,
  updatedAt: _simdi,
);

final _rutinler = <Routine>[
  _rutin('r1', 'Sabah rutini', 'life'),
  _rutin('r2', 'Akşam yürüyüşü', 'health'),
];

String _gunAnahtari(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

List<RoutineLog> _rutinKayitlari(String rutinId) => [
  // Bugün (i = 0) kayıt yok: ayrıntı ve listede "Tamamla" etkin kalır, dokunma
  // hedefi ve karşıtlık kılavuzları devre dışı düğmeyi değil etkin olanı ölçer.
  for (var i = 1; i < 12; i += 2)
    RoutineLog(
      id: '$rutinId-$i',
      routineId: rutinId,
      date: _gunAnahtari(_simdi.subtract(Duration(days: i))),
      completed: true,
      note: i == 1 ? 'Yoğun gün' : null,
      createdAt: _simdi,
      updatedAt: _simdi,
    ),
];

class _SahteRutinDeposu implements RoutineRepository {
  const _SahteRutinDeposu();

  @override
  Future<List<Routine>> listActive({String? moduleType}) async => _rutinler;

  @override
  Future<Routine?> byId(String id) async =>
      _rutinler.where((r) => r.id == id).firstOrNull;

  @override
  Future<List<RoutineLog>> logsForRoutine(
    String routineId, {
    int days = 365,
  }) async => _rutinKayitlari(routineId);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Beklenmeyen depo çağrısı: ${invocation.memberName}');
}

// ---- Uygulama kabuğu ------------------------------------------------------

Widget _uygulama(
  Widget home, {
  required bool koyu,
  required double olcek,
  required Locale dil,
}) {
  // Ekran ikinci rotadadır: `showBack` geri düğmesi (canPop) çizilir ve
  // kılavuzlara girer.
  final router = GoRouter(
    initialLocation: '/ekran',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('kok')),
        routes: [GoRoute(path: 'ekran', builder: (_, _) => home)],
      ),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(body: Text('chat-page')),
      ),
    ],
  );
  addTearDown(router.dispose);
  return ProviderScope(
    overrides: [
      allCategoriesProvider.overrideWithValue(_kategoriler),
      builtInCategoryMapProvider.overrideWithValue(const {'x': 'k3'}),
      categoryEntriesProvider.overrideWithValue(_kayitlar),
      categoryPlansProvider.overrideWithValue(_planlar),
      categoryByIdProvider.overrideWith(
        (ref, id) => _kategoriler.where((k) => k.id == id).firstOrNull,
      ),
      routineRepositoryProvider.overrideWithValue(const _SahteRutinDeposu()),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildAppTheme(
        brightness: koyu ? Brightness.dark : Brightness.light,
      ),
      locale: dil,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(olcek),
          disableAnimations: true,
        ),
        child: child!,
      ),
    ),
  );
}

typedef _Pompa =
    Future<void> Function(
      WidgetTester t, {
      required bool koyu,
      required double olcek,
      required Locale dil,
    });

Future<void> _bekle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Bekleyen zamanlayıcıları boşaltır.
Future<void> _bosalt(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

/// Ekranlar tembel ListView; tüm içerik çizilsin diye uzun yüzey kullanılır.
Size _yuzeyBoyutu(double olcek) => Size(390, olcek > 1 ? 9000 : 3500);

/// [kanit]: asıl içeriğin çizildiğini iddia eder; her dilde koşar.
_Pompa _ekran(
  Widget Function() ekran,
  void Function() kanit,
) => (t, {required koyu, required olcek, required dil}) async {
  t.view.physicalSize = _yuzeyBoyutu(olcek);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_uygulama(ekran(), koyu: koyu, olcek: olcek, dil: dil));
  await _bekle(t);
  expect(find.byType(IconButton), findsWidgets, reason: 'geri düğmesi');
  kanit();
  expect(Localizations.localeOf(t.element(find.byType(Scaffold).last)), dil);
};

final _ekranlar = <String, _Pompa>{
  'Kategoriler': _ekran(() => const CategoriesScreen(), () {
    expect(find.text('Kahve tüketimi'), findsOneWidget);
    expect(find.text('Eski alışkanlık'), findsOneWidget);
  }),
  'Arşivlenmiş kategoriler': _ekran(
    () => const ArchivedCategoriesScreen(),
    () => expect(find.text('Eski alışkanlık'), findsOneWidget),
  ),
  'Kategori ayrıntısı': _ekran(
    () => const CategoryDetailScreen(categoryId: 'k1'),
    () {
      expect(find.text('Haftada en çok 15 fincan'), findsOneWidget);
      expect(find.textContaining('Sabah kahvesi'), findsOneWidget);
    },
  ),
  'Rutin listesi': _ekran(() => const RoutinesListScreen(), () {
    expect(find.text('Sabah rutini'), findsOneWidget);
    expect(find.text('Akşam yürüyüşü'), findsOneWidget);
  }),
  'Rutin ayrıntısı': _ekran(
    () => const RoutineDetailScreen(routineId: 'r1'),
    // Hero kartı etiketi büyütülmüş/birleşmiş çizilir; ısı haritası ve günlük
    // kayıt kartı çizilmiş olmalı (gerçek rutin yüklendi).
    () {
      expect(find.byType(RoutineHeatmap), findsOneWidget);
      // Bugün kayıt yok: "Tamamla" düğmesi etkin, kılavuzlar onu da ölçer.
      expect(
        find.byWidgetPredicate((w) => w is FilledButton && w.onPressed != null),
        findsWidgets,
      );
    },
  ),
  'Rutin içgörüleri': _ekran(
    () => const RoutineInsightsScreen(),
    () => expect(find.textContaining('rutini'), findsWidgets),
  ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  for (final e in _ekranlar.entries) {
    for (final koyu in [false, true]) {
      group('${e.key} (${koyu ? 'koyu' : 'açık'})', () {
        final kilavuzlar = <String, AccessibilityGuideline Function()>{
          'Android dokunma hedefi': () => androidTapTargetGuideline,
          'iOS dokunma hedefi': () => iOSTapTargetGuideline,
          'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
          'metin karşıtlığı': () => stableTextContrastGuideline,
          // Birleşmiş satırların (InkWell/ListTile) metinlerini de ölçer.
          'tüm görünür metin karşıtlığı': () => allVisibleTextContrastGuideline,
        };
        for (final k in kilavuzlar.entries) {
          testWidgets(k.key, (t) async {
            final h = t.ensureSemantics();
            try {
              await e.value(t, koyu: koyu, olcek: 1, dil: const Locale('tr'));
              await expectLater(t, meetsGuideline(k.value()));
            } finally {
              await _bosalt(t);
              h.dispose();
            }
          });
        }
        // Uzun yerel (de) metinler de 2x'te taşmamalı.
        for (final dil in const [Locale('tr'), Locale('de')]) {
          testWidgets('2x metin ölçeği (${dil.languageCode}): taşma yok', (
            t,
          ) async {
            try {
              await e.value(t, koyu: koyu, olcek: 2, dil: dil);
              expect(t.takeException(), isNull);
            } finally {
              await _bosalt(t);
            }
          });
        }
      });
    }
  }
}
