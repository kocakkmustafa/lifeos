// LIFE-UX-04 test yardımcıları: bellek içi Drift + sahte/gerçek aday deposu.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart'
    show dailyEntryRepositoryProvider;
import 'package:lifeos/features/nehir/nehir_screen.dart';
import 'package:lifeos/features/nehir/nehir_sensitive.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// Test için sabit TR/EN metin sarmalayıcıları (ARB'den; bağlam gerekmez).
/// Tarih adları için testte `initializeDateFormatting()` çağrılmalıdır.
final NehirStrings nehirTr = NehirStrings(
  AppLocalizationsTr(),
  const Locale('tr'),
);
final NehirStrings nehirEn = NehirStrings(
  AppLocalizationsEn(),
  const Locale('en'),
);
final NehirB nehirBTr = NehirB(AppLocalizationsTr());

class FakeAdayDeposu implements CaptureCandidateStore {
  FakeAdayDeposu(this.adaylar);
  final List<CaptureCandidate> adaylar;

  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) async => adaylar;

  @override
  Future<CandidateWriteResult> write(
    CaptureCandidate candidate, {
    required String ownerRef,
    bool checkTwin = true,
    bool allowTwin = false,
  }) => throw StateError('Bu testte aday yazılmamalı');

  @override
  Future<void> remove(String id, {required String ownerRef}) =>
      throw StateError('Bu testte aday silinmemeli');
}

/// Yazılan ölçüm/finans kayıtlarını (tür, tutar, GÜN) kaydeden sahte yüzey.
class KayitliYuzey implements QuickCaptureSinks {
  final List<String> cagrilar = [];
  final List<DateTime> gunler = [];
  final List<double> tutarlar = [];

  void _k(String ad, double tutar, DateTime g) {
    cagrilar.add(ad);
    tutarlar.add(tutar);
    gunler.add(g);
  }

  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async =>
      _k('expense', amount, date);

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async => _k(type, amount, date);

  @override
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  ) async => _k(trackerType, value, date);

  @override
  Future<void> setMood(int mood, DateTime date) async =>
      _k('mood', mood.toDouble(), date);

  @override
  Future<void> brainIngest(
    CaptureType type,
    double amount,
    DateTime date,
  ) async {}
}

CaptureCandidate onayliAday(
  CandidateKind kind,
  String raw,
  DateTime gun, {
  double? amount,
  String? unit,
  CaptureSource source = CaptureSource.userManual,
}) => CaptureCandidate(
  kind: kind,
  raw: raw,
  amount: amount,
  unit: unit,
  date: gun,
  status: CandidateStatus.confirmed,
  provenance: SourceProvenance(
    source: source,
    createdAt: gun,
    confidence: 1,
    userConfirmed: true,
    confirmedAt: gun,
  ),
);

/// Bellek içi sağlık günlüğü (Hive yok). `hazir=false` → kutu kapalı.
class SahteSaglikDeposu extends DailyEntryRepository {
  SahteSaglikDeposu({this.hazir = true, List<DailyEntry> baslangic = const []})
    : kayitlar = [...baslangic];
  final bool hazir;
  final List<DailyEntry> kayitlar;

  @override
  bool get isReady => hazir;

  @override
  List<DailyEntry> listEntriesByDate(
    DateTime date, {
    String module = 'health',
  }) => [
    for (final e in kayitlar)
      if (e.module == module && DateUtils.isSameDay(e.date, date)) e,
  ];

  @override
  Future<DailyEntry> addEntry(DailyEntry entry) async {
    kayitlar.add(entry);
    return entry;
  }
}

class HassasAcik extends NehirHassasTercihi {
  @override
  bool build() => true;
}

class NehirOrtam {
  NehirOrtam(this.db) : repo = RoutineRepository(db);
  final AppDatabase db;
  final RoutineRepository repo;

  /// Gerçek (Drift) aday deposu — [pumpNehir] `gercekDepo: true` ile aynı.
  late final DriftCaptureCandidateStore depo = DriftCaptureCandidateStore(db);
}

NehirOrtam bellekOrtami() {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  return NehirOrtam(db);
}

const alanRotalari = [
  '/finance',
  '/health',
  '/education',
  '/life-dashboard',
  '/assets',
];

Widget _hedef(String rota) =>
    Scaffold(appBar: AppBar(), body: Text('HEDEF:$rota'));

/// `/nehir` + sahte hedef rotalar. [solid] true → reduceGlass.
/// [gercekDepo] true → bellek içi Drift aday deposu (yazma/okuma gerçek);
/// false → [adaylar] ile sahte, yazmayan depo. [yuzey]: ölçüm/finans yüzeyi.
Future<GoRouter> pumpNehir(
  WidgetTester tester,
  NehirOrtam ortam, {
  List<CaptureCandidate> adaylar = const [],
  bool solid = false,
  bool gercekDepo = false,
  KayitliYuzey? yuzey,
  double metinOlcegi = 1,
  bool yuksekKontrast = false,
  Brightness parlaklik = Brightness.light,
  String paraBirimi = 'TRY',
  Size boyut = const Size(800, 1600),
  List<Override> ekOverride = const [],
  List<String> ekRotalar = const [],
  SahteSaglikDeposu? saglik,
  Locale locale = const Locale('tr'),
  bool gomulu = false,
  // Most tests read the whole stream, so the choice to show sensitive
  // records is on here. false leaves the app's own stored choice.
  bool hassas = true,
}) async {
  tester.view.physicalSize = boyut;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/nehir',
    routes: [
      GoRoute(
        path: '/nehir',
        builder: (_, _) => NehirScreen(embedded: gomulu),
      ),
      GoRoute(path: '/home', builder: (_, _) => _hedef('/home')),
      GoRoute(
        path: '/insights/cross-domain',
        builder: (_, _) => const Text('ICGORU-HEDEF'),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const Text('BEN-HEDEF')),
      for (final r in [...alanRotalari, ...ekRotalar])
        GoRoute(path: r, builder: (_, _) => _hedef(r)),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        appDatabaseProvider.overrideWithValue(ortam.db),
        captureCandidateStoreProvider.overrideWithValue(
          gercekDepo ? ortam.depo : FakeAdayDeposu(adaylar),
        ),
        quickCaptureApplyProvider.overrideWithValue(
          QuickCaptureApplyService(yuzey ?? KayitliYuzey()),
        ),
        currencyCodeProvider.overrideWith((ref) async => paraBirimi),
        dailyEntryRepositoryProvider.overrideWithValue(
          saglik ?? SahteSaglikDeposu(),
        ),
        if (hassas) nehirHassasProvider.overrideWith(HassasAcik.new),
        ...ekOverride,
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: ThemeData(brightness: parlaklik),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(metinOlcegi),
            highContrast: yuksekKontrast,
          ),
          child: AuroraSettings(reduceGlass: solid, child: child!),
        ),
      ),
    ),
  );
  await settleAsync(tester);
  return router;
}

/// Drift gerçek zamanlı bekler; yükleme göstergesi kalkana dek çerçeve çizilir.
Future<void> settleAsync(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
    if (i >= 2 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  await tester.pumpAndSettle();
}

ProviderContainer kapsayici(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(NehirScreen)));

String gunAnahtari(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
