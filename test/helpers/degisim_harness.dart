// LIFE-UX-05f ortak test yardımcıları: Değişimler ekranı sabit veriyle + golden
// karşılaştırıcısı (küçük sapma toleranslı, yazı tipi Ahem → platformdan bağımsız).
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/insight_scan_runner.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// Sabit "şimdi": hafta/ay aralığındaki veri 2026-05-01..06 → hafta/ay dolu.
final degisimSimdi = DateTime(2026, 5, 7, 12);

/// Veri yok senaryosu için uzak bir "şimdi" (aralıkta kayıt yok).
final degisimBosSimdi = DateTime(2026, 11, 12, 12);

Future<InMemoryBrainRepository> doluBeyin() async {
  final repo = InMemoryBrainRepository();
  final index = InMemorySemanticIndex();
  // L2-098: a connection card needs 14 matched days, so the data runs from
  // 2026-04-21 to 2026-05-06 (16 days). May 1..6 keep their values
  // (6, 7, 8, 5, 9, 7), so the week and month of [degisimSimdi] are unchanged;
  // the ten April days only lie before them. The April values are chosen so
  // that only the same-day pair passes the gate (no lagged echo card).
  const values = [
    5.0, 6.0, 4.0, 9.0, 7.0, 7.0, 5.0, 4.0, 4.0, 4.0, //
    6.0, 7.0, 8.0, 5.0, 9.0, 7.0,
  ];
  final sleep = {for (var i = 0; i < 16; i++) i - 9: values[i]};
  final mood = {...sleep};
  Future<void> add(String kind, Map<int, double> m) async {
    for (final e in m.entries) {
      // Day 1 is 2026-05-01; days ≤ 0 fall in April (DateTime normalises).
      final at = DateTime(2026, 5, e.key, 21);
      final cell = Cell(
        id: '$kind-${e.key}',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.aiInferred,
        data: {'value': e.value},
      );
      await repo.upsertCell(cell);
      await index.put(cell.id, const [1.0, 0.0]);
    }
  }

  await add('sleep', sleep);
  await add('mood', mood);
  return repo;
}

/// Değişimler/içgörü ekranı kabuğu. Tüm erişilebilirlik tercihleri parametre.
Widget degisimKabugu({
  required InMemoryBrainRepository repo,
  required bool degisimler,
  required DateTime simdi,
  Brightness parlaklik = Brightness.light,
  bool camiAzalt = false,
  double metinOlcegi = 1,
  bool kalin = false,
}) {
  SharedPreferences.setMockInitialValues({});
  return ProviderScope(
    overrides: [
      brainRepositoryProvider.overrideWithValue(repo),
      insightScanRunnerProvider.overrideWithValue(scanInsightsHere),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(brightness: parlaklik),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(metinOlcegi), boldText: kalin),
        child: AuroraSettings(
          reduceGlass: camiAzalt,
          reduceMotion: true,
          child: child!,
        ),
      ),
      home: BrainInsightsScreen(
        asTab: true,
        degisimler: degisimler,
        degisimSimdi: simdi,
      ),
    ),
  );
}

void telefonYuzeyi(WidgetTester t, {Size boyut = const Size(320, 640)}) {
  t.view.physicalSize = boyut;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Future<void> cozumle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 100));
}

/// Küçük (≤%1) piksel sapmasına izin veren karşılaştırıcı: yazı tipi Ahem ile
/// platformdan bağımsızdır; bulanıklık ve kenar yumuşatma farkı için tolerans.
class ToleransliKarsilastirici extends LocalFileComparator {
  ToleransliKarsilastirici(super.testFile, {this.tolerans = 0.01});
  final double tolerans;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final sonuc = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (!sonuc.passed && sonuc.diffPercent <= tolerans) return true;
    if (!sonuc.passed) {
      final hata = await generateFailureOutput(sonuc, golden, basedir);
      throw FlutterError(hata);
    }
    return true;
  }
}

ThemeData degisimTema(Brightness b) => buildAppTheme(brightness: b);

Widget degisimKapsa(Widget child, {required bool cam}) =>
    AuroraSettings(reduceGlass: cam, reduceMotion: true, child: child);
